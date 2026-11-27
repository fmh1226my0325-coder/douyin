
import Foundation

/// 抖音作品列表响应模型，兼容常见字段命名。
struct FeedItemList: Decodable, Equatable, Hashable {
    let items: [Aweme]
    var hasMore: Bool?
    var maxCursor: Int64?
    var minCursor: Int64?
    var requestId: String?

    private enum CodingKeys: String, CodingKey {
        case items
        case awemeList = "aweme_list"
        case hasMore
        case hasMoreSnake = "has_more"
        case maxCursor
        case maxCursorSnake = "max_cursor"
        case minCursor
        case minCursorSnake = "min_cursor"
        case requestId
        case requestIdSnake = "request_id"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        self.items = try c.decodeIfPresent([Aweme].self, forKey: .items)
            ?? c.decodeIfPresent([Aweme].self, forKey: .awemeList)
            ?? []

        self.hasMore = Self.decodeBool(c, .hasMore)
            ?? Self.decodeBool(c, .hasMoreSnake)

        self.maxCursor = Self.decodeInt64(c, .maxCursor)
            ?? Self.decodeInt64(c, .maxCursorSnake)

        self.minCursor = Self.decodeInt64(c, .minCursor)
            ?? Self.decodeInt64(c, .minCursorSnake)

        self.requestId = try c.decodeIfPresent(String.self, forKey: .requestId)
            ?? c.decodeIfPresent(String.self, forKey: .requestIdSnake)
    }

    private static func decodeBool(
        _ container: KeyedDecodingContainer<CodingKeys>,
        _ key: CodingKeys
    ) -> Bool? {
        if let value = try? container.decode(Bool.self, forKey: key) {
            return value
        }
        if let value = try? container.decode(Int.self, forKey: key) {
            return value != 0
        }
        return nil
    }

    private static func decodeInt64(
        _ container: KeyedDecodingContainer<CodingKeys>,
        _ key: CodingKeys
    ) -> Int64? {
        if let value = try? container.decode(Int64.self, forKey: key) {
            return value
        }
        if let value = try? container.decode(String.self, forKey: key) {
            return Int64(value)
        }
        return nil
    }
}
