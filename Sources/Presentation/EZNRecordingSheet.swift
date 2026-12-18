// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI
import AVFoundation

struct EZNRecordingSheet: View {
    let eznContextTitle: String
    let eznContextText: String
    @Environment(\.dismiss) private var eznDismiss
    @StateObject private var eznRecorder = EZNRecordingController()
    @State private var eznPlayer: AVAudioPlayer?
    @State private var eznPlaying = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                VStack(spacing: 5) {
                    Text(eznContextTitle).font(.system(size: 18, weight: .bold))
                    Text(eznContextText).font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary).multilineTextAlignment(.center)
                }
                .padding(.top, 8)

                ZStack {
                    Circle().fill(EZNTheme.paleBlue).frame(width: 150, height: 150)
                    Circle().fill(EZNTheme.primary.opacity(0.08)).frame(width: 120, height: 120)
                    Image(systemName: eznRecorder.eznIsRecording ? "waveform" : "mic.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(EZNTheme.primary)
                }
                .scaleEffect(eznRecorder.eznIsRecording && !eznRecorder.eznIsPaused ? 1.04 : 1)
                .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: eznRecorder.eznIsRecording)

                Text(eznRecorder.eznTimeText)
                    .font(.system(size: 30, weight: .semibold, design: .monospaced))
                    .foregroundStyle(EZNTheme.textPrimary)

                ScrollView {
                    Text(eznRecorder.eznTranscript.isEmpty ? "开始朗读后，识别文字会实时显示在这里" : eznRecorder.eznTranscript)
                        .font(.system(size: 13))
                        .foregroundStyle(eznRecorder.eznTranscript.isEmpty ? EZNTheme.textSecondary : EZNTheme.textPrimary)
                        .lineSpacing(4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(EZNTheme.pageBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .frame(maxHeight: 140)

                if let eznError = eznRecorder.eznError {
                    Text(eznError).font(.system(size: 11)).foregroundStyle(EZNTheme.warning).multilineTextAlignment(.center)
                }
                if let eznSavedURL = eznRecorder.eznSavedURL {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(EZNTheme.success)
                        Text("录音已保存").font(.system(size: 12))
                        Spacer()
                        Button {
                            eznPlay(eznSavedURL)
                        } label: {
                            Label(eznPlaying ? "停止" : "试听", systemImage: eznPlaying ? "stop.fill" : "play.fill")
                                .font(.system(size: 11))
                                .foregroundStyle(EZNTheme.primary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(10)
                    .background(EZNTheme.lightSuccess)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                }

                HStack(spacing: 12) {
                    if eznRecorder.eznIsRecording {
                        Button {
                            if eznRecorder.eznIsPaused { eznRecorder.eznResume() } else { eznRecorder.eznPause() }
                        } label: {
                            Label(eznRecorder.eznIsPaused ? "继续" : "暂停", systemImage: eznRecorder.eznIsPaused ? "play.fill" : "pause.fill")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(EZNTheme.primary)
                                .frame(maxWidth: .infinity).frame(height: 46)
                                .background(EZNTheme.paleBlue).clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                        Button {
                            eznRecorder.eznStop()
                        } label: {
                            Label("完成", systemImage: "stop.fill")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity).frame(height: 46)
                                .background(EZNTheme.primary).clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button {
                            Task { await eznRecorder.eznStart() }
                        } label: {
                            Label("开始录音", systemImage: "mic.fill")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .buttonStyle(EZNPrimaryButtonStyle())
                    }
                }
                if eznRecorder.eznIsRecording {
                    Button("取消录音", role: .destructive) {
                        eznRecorder.eznCancel()
                    }
                    .font(.system(size: 12))
                }
                Spacer(minLength: 0)
            }
            .padding(20)
            .background(EZNTheme.pageBackground.ignoresSafeArea())
            .navigationTitle("朗读录音")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        eznRecorder.eznCancel()
                        eznDismiss()
                    }
                }
            }
            .onDisappear {
                eznRecorder.eznStop()
                eznPlayer?.stop()
            }
        }
        .presentationDetents([.large])
    }

    private func eznPlay(_ eznUrl: URL) {
        if eznPlaying {
            eznPlayer?.stop()
            eznPlaying = false
            return
        }
        do {
            let eznSession = AVAudioSession.sharedInstance()
            try eznSession.setCategory(.playback, mode: .spokenAudio)
            try eznSession.setActive(true)
            let eznPlayer = try AVAudioPlayer(contentsOf: eznUrl)
            eznPlayer.play()
            self.eznPlayer = eznPlayer
            eznPlaying = true
        } catch {
            eznPlaying = false
        }
    }
}
