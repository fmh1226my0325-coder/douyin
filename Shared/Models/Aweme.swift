
import Foundation

/// 作品数据模型，兼容驼峰与下划线 JSON 字段。
struct Aweme: Decodable, Equatable, Hashable {
    let aid: String?
    let desc: String?
    let author: User?
    let video: Video?
    let shareUrl: String?
    let createTime: Int?
    let awemeType: Int?
    let isAd: Bool?

    enum CodingKeys: String, CodingKey {
        case aid
        case awemeId = "aweme_id"
        case desc, author, video
        case shareUrl
        case shareUrlSnake = "share_url"
        case createTime
        case createTimeSnake = "create_time"
        case awemeType
        case awemeTypeSnake = "aweme_type"
        case isAd
        case isAdSnake = "is_ad"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        self.aid = Self.decodeID(c, .aid)
            ?? Self.decodeID(c, .awemeId)
        self.desc = try c.decodeIfPresent(String.self, forKey: .desc)
        self.author = try c.decodeIfPresent(User.self, forKey: .author)
        self.video = try c.decodeIfPresent(Video.self, forKey: .video)
        self.shareUrl = try c.decodeIfPresent(String.self, forKey: .shareUrl)
            ?? c.decodeIfPresent(String.self, forKey: .shareUrlSnake)
        self.createTime = try c.decodeIfPresent(Int.self, forKey: .createTime)
            ?? c.decodeIfPresent(Int.self, forKey: .createTimeSnake)
        self.awemeType = try c.decodeIfPresent(Int.self, forKey: .awemeType)
            ?? c.decodeIfPresent(Int.self, forKey: .awemeTypeSnake)
        self.isAd = try c.decodeIfPresent(Bool.self, forKey: .isAd)
            ?? c.decodeIfPresent(Bool.self, forKey: .isAdSnake)
    }

    private static func decodeID(
        _ container: KeyedDecodingContainer<CodingKeys>,
        _ key: CodingKeys
    ) -> String? {
        if let value = try? container.decode(String.self, forKey: key) {
            return value
        }
        if let value = try? container.decode(Int64.self, forKey: key) {
            return String(value)
        }
        return nil
    }
}
