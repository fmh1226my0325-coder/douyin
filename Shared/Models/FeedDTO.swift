
import Foundation

struct VideoItem: Identifiable, Hashable {
    let id: String
    let title: String
    let creator: String
    let creatorID: String?
    let signature: String?
    let streamURL: URL?
    let coverURL: URL?
    let avatarURL: URL?
    let shareURL: URL?
    let attribution: String?

    static func == (lhs: VideoItem, rhs: VideoItem) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct PagedResult<Element> {
    let items: [Element]
    let nextCursor: String?
    let hasMore: Bool
}

/// 同时支持标准化授权后端响应和 aweme_list 响应。
struct FeedResponse: Decodable {
    let videos: [VideoDTO]
    let awemeItems: [Aweme]
    let nextCursor: String?
    let hasMore: Bool

    private enum CodingKeys: String, CodingKey {
        case videos
        case awemeList = "aweme_list"
        case nextCursor
        case nextCursorSnake = "next_cursor"
        case maxCursor = "max_cursor"
        case hasMore = "has_more"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        videos = try c.decodeIfPresent([VideoDTO].self, forKey: .videos) ?? []
        awemeItems = try c.decodeIfPresent([Aweme].self, forKey: .awemeList) ?? []

        let explicitCursor = try c.decodeIfPresent(String.self, forKey: .nextCursor)
            ?? c.decodeIfPresent(String.self, forKey: .nextCursorSnake)

        let more = Self.decodeBool(c, forKey: .hasMore)
        hasMore = more ?? (explicitCursor != nil)

        if let explicitCursor, !explicitCursor.isEmpty {
            nextCursor = explicitCursor
        } else if hasMore {
            nextCursor = Self.decodeStringOrInteger(c, forKey: .maxCursor)
        } else {
            nextCursor = nil
        }
    }

    private static func decodeBool(
        _ c: KeyedDecodingContainer<CodingKeys>,
        forKey key: CodingKeys
    ) -> Bool? {
        if let value = try? c.decode(Bool.self, forKey: key) {
            return value
        }
        if let value = try? c.decode(Int.self, forKey: key) {
            return value == 1
        }
        return nil
    }

    private static func decodeStringOrInteger(
        _ c: KeyedDecodingContainer<CodingKeys>,
        forKey key: CodingKeys
    ) -> String? {
        if let value = try? c.decode(String.self, forKey: key) {
            return value.isEmpty ? nil : value
        }
        if let value = try? c.decode(Int64.self, forKey: key) {
            return String(value)
        }
        return nil
    }
}

struct VideoDTO: Decodable {
    let id: String
    var title: String?
    var author: String?
    var authorID: String?
    var signature: String?
    var videoURL: String?
    var shareURL: String?
    var coverURL: String?
    var avatarURL: String?

    enum CodingKeys: String, CodingKey {
        case id, title, author, authorID, signature
        case videoURL, shareURL, coverURL, avatarURL
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        id = try c.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        title = try c.decodeIfPresent(String.self, forKey: .title)
        author = try c.decodeIfPresent(String.self, forKey: .author)
        authorID = try c.decodeIfPresent(String.self, forKey: .authorID)
        signature = try c.decodeIfPresent(String.self, forKey: .signature)
        videoURL = try c.decodeIfPresent(String.self, forKey: .videoURL)
        shareURL = try c.decodeIfPresent(String.self, forKey: .shareURL)
        coverURL = try c.decodeIfPresent(String.self, forKey: .coverURL)
        avatarURL = try c.decodeIfPresent(String.self, forKey: .avatarURL)

        let snake = try decoder.container(keyedBy: SnakeKeys.self)
        if authorID == nil { authorID = try snake.decodeIfPresent(String.self, forKey: .authorID) }
        if videoURL == nil { videoURL = try snake.decodeIfPresent(String.self, forKey: .videoURL) }
        if shareURL == nil { shareURL = try snake.decodeIfPresent(String.self, forKey: .shareURL) }
        if coverURL == nil { coverURL = try snake.decodeIfPresent(String.self, forKey: .coverURL) }
        if avatarURL == nil { avatarURL = try snake.decodeIfPresent(String.self, forKey: .avatarURL) }
    }

    private enum SnakeKeys: String, CodingKey {
        case authorID = "author_id"
        case videoURL = "video_url"
        case shareURL = "share_url"
        case coverURL = "cover_url"
        case avatarURL = "avatar_url"
    }

    func toItem() -> VideoItem {
        VideoItem(
            id: id,
            title: title ?? "未命名作品",
            creator: author ?? "未知作者",
            creatorID: authorID,
            signature: signature,
            streamURL: Self.httpsURL(videoURL),
            coverURL: Self.httpURL(coverURL),
            avatarURL: Self.httpURL(avatarURL),
            shareURL: Self.httpURL(shareURL),
            attribution: nil
        )
    }

    private static func httpsURL(_ raw: String?) -> URL? {
        guard let raw, let url = URL(string: raw),
              url.scheme?.lowercased() == "https" else { return nil }
        return url
    }

    private static func httpURL(_ raw: String?) -> URL? {
        guard let raw, let url = URL(string: raw),
              ["https", "http"].contains(url.scheme?.lowercased() ?? "") else {
            return nil
        }
        return url
    }
}

extension Aweme {
    /// 仅用于已授权数据源。
    func toItem() -> VideoItem {
        let cover = video?.preferredCover?.firstURL
        let stream = video?.playAddr?.firstURL
        let avatar = author?.preferredAvatar?.firstURL

        return VideoItem(
            id: aid ?? UUID().uuidString,
            title: desc ?? "未命名作品",
            creator: author?.displayName ?? "未知作者",
            creatorID: author?.uid,
            signature: author?.signature,
            streamURL: Self.httpsURL(stream),
            coverURL: cover,
            avatarURL: avatar,
            shareURL: shareUrl.flatMap(URL.init(string:)),
            attribution: nil
        )
    }

    private static func httpsURL(_ url: URL?) -> URL? {
        guard let url, url.scheme?.lowercased() == "https" else { return nil }
        return url
    }
}
