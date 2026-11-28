
import Foundation

protocol FeedServicing {
    func loadFeed(cursor: String?, limit: Int) async throws -> PagedResult<VideoItem>
}

final class AuthorizedBackendFeedService: FeedServicing {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func loadFeed(cursor: String?, limit: Int) async throws -> PagedResult<VideoItem> {
        guard client.isConfigured else {
            throw APIError.notConfigured("真实视频数据后端地址尚未配置。")
        }

        var query = [URLQueryItem(name: "limit", value: String(limit))]
        if let cursor, !cursor.isEmpty {
            query.append(URLQueryItem(name: "cursor", value: cursor))
        }

        let response: FeedResponse = try await client.get(
            Endpoint(path: "/v1/douyin/hot", queryItems: query),
            as: FeedResponse.self
        )

        let items = response.videos.map { $0.toItem() }
            + response.awemeItems.map { $0.toItem() }

        return PagedResult(
            items: items,
            nextCursor: response.nextCursor,
            hasMore: response.hasMore
        )
    }
}

final class FeedService: FeedServicing {
    private(set) var isUsingDemoData = false
    private let backend: AuthorizedBackendFeedService

    init(client: APIClient) {
        self.backend = AuthorizedBackendFeedService(client: client)
    }

    func loadFeed(cursor: String?, limit: Int) async throws -> PagedResult<VideoItem> {
        isUsingDemoData = false
        return try await backend.loadFeed(cursor: cursor, limit: limit)
    }
}
