
import SwiftUI
import AVKit

struct WatchFeedView: View {
    @StateObject private var playback = VideoPlaybackManager()
    private let service: FeedService

    @State private var videos: [VideoItem] = []
    @State private var index = 0
    @State private var isLoading = true
    @State private var errorMessage: String?

    init() {
        let client = APIClient(
            baseURL: AppConfiguration.backendBaseURL,
            auth: AppAuthProvider()
        )
        self.service = FeedService(client: client)
    }

    var body: some View {
        Group {
            if isLoading {
                ProgressView("加载中…")
            } else if let errorMessage {
                VStack(spacing: 8) {
                    Image(systemName: "wifi.exclamationmark")
                        .font(.title2)

                    Text(errorMessage)
                        .font(.footnote)
                        .multilineTextAlignment(.center)
                        .lineLimit(5)

                    Button("重试") {
                        Task { await load() }
                    }
                }
                .padding()
            } else if videos.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "play.rectangle")
                        .font(.title2)

                    Text("暂无可播放视频")
                        .font(.headline)

                    Text("请先配置有授权的视频数据源")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            } else {
                TabView(selection: $index) {
                    ForEach(videos.indices, id: \.self) { itemIndex in
                        videoPage(videos[itemIndex], at: itemIndex)
                            .tag(itemIndex)
                    }
                }
                .tabViewStyle(.verticalPage)
                .onChange(of: index) { _, newIndex in
                    guard videos.indices.contains(newIndex) else {
                        return
                    }
                    playback.play(videos[newIndex])
                }
            }
        }
        .task {
            await load()
        }
        .onDisappear {
            playback.stop()
        }
    }

    private func videoPage(
        _ video: VideoItem,
        at itemIndex: Int
    ) -> some View {
        VStack(spacing: 5) {
            VStack(spacing: 2) {
                Text(video.title)
                    .font(.headline)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)

                Text(video.creator)
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Text("\(itemIndex + 1) / \(videos.count)")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            if itemIndex == index {
                VideoPlayer(player: playback.player)
                    .frame(maxHeight: .infinity)
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(.black.opacity(0.25))

                    Image(systemName: "play.rectangle")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
                .frame(maxHeight: .infinity)
            }

            if itemIndex == index {
                HStack(spacing: 12) {
                    Button {
                        playback.togglePlayback()
                    } label: {
                        Image(
                            systemName: playback.isPlaying
                                ? "pause.fill"
                                : "play.fill"
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel(
                        playback.isPlaying ? "暂停" : "播放"
                    )

                    Button {
                        playback.retry(video)
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel("重新播放")
                }

                if let error = playback.playbackError {
                    Text(error.localizedDescription)
                        .font(.system(size: 9))
                        .foregroundStyle(.orange)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                }
            } else {
                Text("向上或向下滑动切换")
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 3)
    }

    @MainActor
    private func load() async {
        isLoading = true
        errorMessage = nil
        playback.stop()

        do {
            let result = try await service.loadFeed(
                cursor: nil,
                limit: AppConfiguration.pageSize
            )

            videos = result.items
            index = 0

            if let firstVideo = videos.first {
                playback.play(firstVideo)
            }
        } catch {
            videos = []
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
