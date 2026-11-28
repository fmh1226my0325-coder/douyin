
import Foundation

/// 全局应用配置。
///
/// iPhone 和 Apple Watch 共用同一个授权后端地址。
/// 后端仅提供已获授权、允许在本 App 中播放的视频数据。
enum AppConfiguration {

    /// Cloudflare Worker API 基础地址。
    static let backendBaseURL: URL? = URL(
        string: "https://douyinlite-api.fmh1226my0325.workers.dev"
    )

    /// 每页加载的视频数量。
    static let pageSize: Int = 8
}
