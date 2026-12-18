// Architecture: EventDrivenState
// Layer: Presentation

import Foundation
import AVFoundation

@MainActor
final class EZNLearningAudioPlayer: NSObject, ObservableObject {
    @Published private(set) var eznPlayingID: String?
    @Published private(set) var eznProgress: Double = 0
    @Published private(set) var eznIsPlaying = false
    @Published var eznMessage: String?

    private var eznPlayer: AVAudioPlayer?
    private var eznTimer: Timer?

    func eznToggle(eznID: String, eznResource: String) {
        if eznPlayingID == eznID {
            eznStop()
            return
        }
        eznStop()
        guard let eznUrl = Bundle.main.url(forResource: eznResource, withExtension: "wav") else {
            eznMessage = "音频暂不可用"
            return
        }
        do {
            let eznSession = AVAudioSession.sharedInstance()
            try eznSession.setCategory(.playback, mode: .spokenAudio)
            try eznSession.setActive(true)
            let eznPlayer = try AVAudioPlayer(contentsOf: eznUrl)
            eznPlayer.prepareToPlay()
            eznPlayer.play()
            self.eznPlayer = eznPlayer
            self.eznPlayingID = eznID
            self.eznProgress = 0
            self.eznIsPlaying = true
            eznTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
                Task { @MainActor in
                    guard let self else { return }
                    self.eznTick()
                }
            }
        } catch {
            eznMessage = "音频播放失败，请稍后重试"
        }
    }

    func eznStop() {
        eznPlayer?.stop()
        eznPlayer = nil
        eznTimer?.invalidate()
        eznTimer = nil
        eznPlayingID = nil
        eznIsPlaying = false
        eznProgress = 0
    }

    private func eznTick() {
        guard let eznPlayer else { return }
        if eznPlayer.duration > 0 {
            eznProgress = min(1, eznPlayer.currentTime / eznPlayer.duration)
        }
        if !eznPlayer.isPlaying {
            eznStop()
        }
    }
}
