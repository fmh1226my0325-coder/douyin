
import AVFoundation
import AVKit
import Combine
import Foundation

/// iPhone 与 Apple Watch 各自持有独立播放器。
@MainActor
final class VideoPlaybackManager: ObservableObject {
    @Published private(set) var currentVideoID: String?
    @Published private(set) var isPlaying = false
    @Published private(set) var playbackError: APIError?

    let player = AVPlayer()

    private var currentURL: URL?
    private var itemObservers: [Any] = []

    init() {
        player.automaticallyWaitsToMinimizeStalling = true
        player.actionAtItemEnd = .pause
    }

    func play(_ video: VideoItem, preloadedItem: AVPlayerItem? = nil) {
        // 同一作品已有有效播放器项目时，只恢复播放。
        if currentVideoID == video.id && currentURL == video.streamURL {
            guard currentURL != nil, player.currentItem != nil else {
                isPlaying = false
                playbackError = .mediaNotAuthorized
                return
            }

            player.play()
            isPlaying = true
            return
        }

        player.pause()
        detachItem()

        currentVideoID = video.id
        currentURL = nil
        playbackError = nil
        isPlaying = false

        guard let url = video.streamURL,
              ["https", "http"].contains(url.scheme?.lowercased() ?? "") else {
            playbackError = .mediaNotAuthorized
            return
        }

        currentURL = url

        let item = preloadedItem ?? AVPlayerItem(url: url)
        attachItem(item)
        player.replaceCurrentItem(with: item)
        player.play()
        isPlaying = true
    }

    func togglePlayback() {
        // 没有真实播放项目时，不能错误地显示“正在播放”。
        guard currentURL != nil, player.currentItem != nil else {
            isPlaying = false
            if currentVideoID != nil {
                playbackError = .mediaNotAuthorized
            }
            return
        }

        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
    }

    func retry(_ video: VideoItem) {
        player.pause()
        detachItem()
        currentVideoID = nil
        currentURL = nil
        playbackError = nil
        isPlaying = false
        play(video)
    }

    func stop() {
        player.pause()
        detachItem()
        currentVideoID = nil
        currentURL = nil
        playbackError = nil
        isPlaying = false
    }

    private func attachItem(_ item: AVPlayerItem) {
        itemObservers.append(
            item.observe(\.status, options: [.new]) { [weak self] observed, _ in
                Task { @MainActor in
                    guard let self else { return }

                    if observed.status == .failed {
                        self.playbackError = .network(
                            observed.error?.localizedDescription ?? "视频播放失败"
                        )
                        self.isPlaying = false
                    }
                }
            }
        )

        itemObservers.append(
            NotificationCenter.default.addObserver(
                forName: .AVPlayerItemFailedToPlayToEndTime,
                object: item,
                queue: .main
            ) { [weak self] notification in
                Task { @MainActor in
                    guard let self else { return }

                    let error = notification.userInfo?[
                        AVPlayerItemFailedToPlayToEndTimeErrorKey
                    ] as? Error

                    self.playbackError = .network(
                        error?.localizedDescription ?? "播放中断，请重试"
                    )
                    self.isPlaying = false
                }
            }
        )
    }

    private func detachItem() {
        for observer in itemObservers {
            if let observation = observer as? NSKeyValueObservation {
                observation.invalidate()
            } else {
                NotificationCenter.default.removeObserver(observer)
            }
        }

        itemObservers.removeAll()
        player.replaceCurrentItem(with: nil)
    }
}
