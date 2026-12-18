// Architecture: EventDrivenState
// Layer: Presentation

import Foundation
import AVFoundation
import Speech

/// 音频 tap 在实时线程回调，这里把共享 buffer 的写入限定在一个受锁保护的上下文中。
final class EZNAudioTapContext: @unchecked Sendable {
    private let eznRequest: SFSpeechAudioBufferRecognitionRequest
    private var eznFile: AVAudioFile?
    private let eznLock = NSLock()

    init(eznRequest: SFSpeechAudioBufferRecognitionRequest, eznFile: AVAudioFile?) {
        self.eznRequest = eznRequest
        self.eznFile = eznFile
    }

    func eznAppend(_ eznBuffer: AVAudioPCMBuffer) {
        eznLock.lock()
        defer { eznLock.unlock() }
        eznRequest.append(eznBuffer)
        if eznFile != nil {
            try? eznFile?.write(from: eznBuffer)
        }
    }

    func eznFinish() {
        eznLock.lock()
        defer { eznLock.unlock() }
        eznRequest.endAudio()
        eznFile = nil
    }
}

@MainActor
final class EZNRecordingController: ObservableObject {
    @Published private(set) var eznIsRecording = false
    @Published private(set) var eznIsPaused = false
    @Published private(set) var eznTranscript = ""
    @Published private(set) var eznElapsed: TimeInterval = 0
    @Published private(set) var eznSavedURL: URL?
    @Published var eznError: String?

    private let eznEngine = AVAudioEngine()
    private let eznRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var eznRequest: SFSpeechAudioBufferRecognitionRequest?
    private var eznTask: SFSpeechRecognitionTask?
    private var eznTapContext: EZNAudioTapContext?
    private var eznTimer: Timer?
    private var eznStartedAt = Date()
    private var eznAccumulated: TimeInterval = 0

    var eznTimeText: String {
        let eznTotal = Int(eznElapsed)
        return String(format: "%02d:%02d", eznTotal / 60, eznTotal % 60)
    }

    func eznStart() async {
        guard !eznIsRecording else { return }
        eznTranscript = ""
        eznElapsed = 0
        eznAccumulated = 0
        eznSavedURL = nil
        eznError = nil

        let eznSpeechAllowed = await eznRequestSpeechAuthorization()
        let eznMicAllowed = await eznRequestRecordPermission()
        guard eznMicAllowed else {
            eznError = "未获得麦克风权限，无法录音"
            return
        }
        let eznSession = AVAudioSession.sharedInstance()
        do {
            try eznSession.setCategory(.record, mode: .measurement, options: [.duckOthers, .allowBluetoothHFP])
            try eznSession.setActive(true)
        } catch {
            eznError = "音频会话启动失败：\(error.localizedDescription)"
            return
        }

        let eznFolder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let eznRecordingFolder = eznFolder.appendingPathComponent("EZNRecordings", isDirectory: true)
        try? FileManager.default.createDirectory(at: eznRecordingFolder, withIntermediateDirectories: true)
        let eznUrl = eznRecordingFolder.appendingPathComponent("recording-\(Int(Date().timeIntervalSince1970)).m4a")

        let eznInput = eznEngine.inputNode
        let eznFormat = eznInput.outputFormat(forBus: 0)
        guard eznFormat.sampleRate > 0, eznFormat.channelCount > 0 else {
            eznError = "无法获取麦克风音频格式"
            return
        }
        let eznSettings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: eznFormat.sampleRate,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        var eznFile: AVAudioFile?
        do {
            eznFile = try AVAudioFile(forWriting: eznUrl, settings: eznSettings)
        } catch {
            let eznFallback = eznRecordingFolder.appendingPathComponent("recording-\(Int(Date().timeIntervalSince1970)).caf")
            eznFile = try? AVAudioFile(forWriting: eznFallback, settings: eznFormat.settings)
            eznError = "已改用无损格式保存录音"
        }

        let eznRequest = SFSpeechAudioBufferRecognitionRequest()
        eznRequest.shouldReportPartialResults = true
        eznRequest.requiresOnDeviceRecognition = false
        self.eznRequest = eznRequest
        let eznTapContext = EZNAudioTapContext(eznRequest: eznRequest, eznFile: eznFile)
        self.eznTapContext = eznTapContext

        eznInput.installTap(onBus: 0, bufferSize: 1024, format: eznFormat) { eznBuffer, _ in
            eznTapContext.eznAppend(eznBuffer)
        }

        if eznSpeechAllowed, let eznRecognizer, eznRecognizer.isAvailable {
            eznTask = eznRecognizer.recognitionTask(with: eznRequest) { [weak self] eznResult, eznRecognitionError in
                guard let self else { return }
                Task { @MainActor in
                    if let eznResult {
                        self.eznTranscript = eznResult.bestTranscription.formattedString
                    }
                    if let eznRecognitionError, self.eznIsRecording {
                        self.eznError = "语音识别中断：\(eznRecognitionError.localizedDescription)"
                    }
                }
            }
        } else if eznSpeechAllowed {
            eznError = "语音识别暂不可用，录音仍会保存"
        } else {
            eznError = "未获得语音识别权限，录音仍会保存"
        }

        do {
            eznEngine.prepare()
            try eznEngine.start()
            eznIsRecording = true
            eznIsPaused = false
            eznStartedAt = Date()
            eznTimer?.invalidate()
            eznTimer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
                Task { @MainActor in
                    guard let self, self.eznIsRecording, !self.eznIsPaused else { return }
                    self.eznElapsed = self.eznAccumulated + Date().timeIntervalSince(self.eznStartedAt)
                }
            }
        } catch {
            eznInput.removeTap(onBus: 0)
            self.eznTapContext = nil
            self.eznRequest = nil
            eznError = "录音启动失败：\(error.localizedDescription)"
        }
    }

    func eznPause() {
        guard eznIsRecording, !eznIsPaused else { return }
        eznEngine.pause()
        eznAccumulated = eznElapsed
        eznIsPaused = true
    }

    func eznResume() {
        guard eznIsRecording, eznIsPaused else { return }
        do {
            try eznEngine.start()
            eznStartedAt = Date()
            eznIsPaused = false
        } catch {
            eznError = "继续录音失败：\(error.localizedDescription)"
        }
    }

    func eznStop() {
        guard eznIsRecording else { return }
        if eznIsPaused {
            eznAccumulated = eznElapsed
        }
        eznEngine.stop()
        eznEngine.inputNode.removeTap(onBus: 0)
        eznTapContext?.eznFinish()
        eznTask?.cancel()
        eznTask = nil
        eznRequest = nil
        eznTapContext = nil
        eznTimer?.invalidate()
        eznTimer = nil
        eznIsRecording = false
        eznIsPaused = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        let eznFolder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let eznRecordingFolder = eznFolder.appendingPathComponent("EZNRecordings", isDirectory: true)
        let eznFiles = (try? FileManager.default.contentsOfDirectory(at: eznRecordingFolder, includingPropertiesForKeys: [.creationDateKey])) ?? []
        eznSavedURL = eznFiles
            .filter { $0.lastPathComponent.hasPrefix("recording-") }
            .sorted { ($0.lastPathComponent) > ($1.lastPathComponent) }
            .first
    }

    func eznCancel() {
        eznStop()
        if let eznSavedURL {
            try? FileManager.default.removeItem(at: eznSavedURL)
        }
        eznSavedURL = nil
        eznTranscript = ""
        eznElapsed = 0
    }

    private func eznRequestSpeechAuthorization() async -> Bool {
        await withCheckedContinuation { eznContinuation in
            SFSpeechRecognizer.requestAuthorization { eznStatus in
                eznContinuation.resume(returning: eznStatus == .authorized)
            }
        }
    }

    private func eznRequestRecordPermission() async -> Bool {
        await withCheckedContinuation { eznContinuation in
            if #available(iOS 17.0, *) {
                AVAudioApplication.requestRecordPermission { eznGranted in
                    eznContinuation.resume(returning: eznGranted)
                }
            } else {
                AVAudioSession.sharedInstance().requestRecordPermission { eznGranted in
                    eznContinuation.resume(returning: eznGranted)
                }
            }
        }
    }
}
