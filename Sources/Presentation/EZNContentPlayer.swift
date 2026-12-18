// Architecture: EventDrivenState
// Layer: Presentation

import Foundation
import AVFoundation

@MainActor
final class EZNContentPlayer: ObservableObject {
    @Published private(set) var eznCurrentSong: EZNRecord?
    @Published private(set) var eznIsPlaying = false
    @Published private(set) var eznProgress: Double = 0
    @Published var eznMode = 0 // 0 循环，1 单曲
    @Published var eznMessage: String?

    private var eznSongs: [EZNRecord] = []
    private var eznPlayer: AVAudioPlayer?
    private var eznTimer: Timer?

    var eznCurrentTimeText: String {
        guard let eznPlayer else { return "00:00" }
        return eznTimeText(eznPlayer.currentTime)
    }

    var eznDurationText: String {
        guard let eznPlayer else { return "00:00" }
        return eznTimeText(eznPlayer.duration)
    }

    func eznPlay(_ eznSong: EZNRecord, eznQueue: [EZNRecord]) {
        self.eznSongs = eznQueue
        eznLoad(eznSong)
    }

    func eznToggle() {
        guard let eznPlayer else { return }
        if eznPlayer.isPlaying {
            eznPlayer.pause()
            eznIsPlaying = false
            eznTimer?.invalidate()
        } else {
            eznPlayer.play()
            eznIsPlaying = true
            eznStartTimer()
        }
    }

    func eznNext() {
        guard !eznSongs.isEmpty else { return }
        let eznIndex = eznSongs.firstIndex { $0.code == eznCurrentSong?.code } ?? -1
        let eznNextIndex = (eznIndex + 1) % eznSongs.count
        eznLoad(eznSongs[eznNextIndex])
    }

    func eznPrevious() {
        guard !eznSongs.isEmpty else { return }
        let eznIndex = eznSongs.firstIndex { $0.code == eznCurrentSong?.code } ?? 0
        let eznPreviousIndex = (eznIndex - 1 + eznSongs.count) % eznSongs.count
        eznLoad(eznSongs[eznPreviousIndex])
    }

    func eznSeek(_ eznValue: Double) {
        guard let eznPlayer else { return }
        eznPlayer.currentTime = max(0, min(eznPlayer.duration, eznPlayer.duration * eznValue))
        eznProgress = eznValue
    }

    func eznStop() {
        eznPlayer?.stop()
        eznTimer?.invalidate()
        eznPlayer = nil
        eznIsPlaying = false
        eznCurrentSong = nil
    }

    private func eznLoad(_ eznSong: EZNRecord) {
        eznPlayer?.stop()
        eznTimer?.invalidate()
        guard let eznResource = eznSong.eznValue("audio"),
              let eznUrl = Bundle.main.url(forResource: eznResource, withExtension: "wav") else {
            eznMessage = "儿歌音频暂不可用"
            return
        }
        do {
            let eznSession = AVAudioSession.sharedInstance()
            try eznSession.setCategory(.playback, mode: .default)
            try eznSession.setActive(true)
            let eznPlayer = try AVAudioPlayer(contentsOf: eznUrl)
            eznPlayer.prepareToPlay()
            eznPlayer.numberOfLoops = eznMode == 1 ? -1 : 0
            eznPlayer.play()
            self.eznPlayer = eznPlayer
            eznCurrentSong = eznSong
            eznIsPlaying = true
            eznProgress = 0
            eznStartTimer()
        } catch {
            eznMessage = "儿歌播放失败，请稍后重试"
        }
    }

    private func eznStartTimer() {
        eznTimer?.invalidate()
        eznTimer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, let eznPlayer = self.eznPlayer else { return }
                self.eznProgress = eznPlayer.duration > 0 ? eznPlayer.currentTime / eznPlayer.duration : 0
                if !eznPlayer.isPlaying && self.eznIsPlaying {
                    if self.eznMode == 0 {
                        self.eznNext()
                    } else {
                        self.eznIsPlaying = false
                    }
                }
            }
        }
    }

    private func eznTimeText(_ eznSeconds: Double) -> String {
        let eznTotal = max(0, Int(eznSeconds.rounded()))
        return String(format: "%02d:%02d", eznTotal / 60, eznTotal % 60)
    }
}
