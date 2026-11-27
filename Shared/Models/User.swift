
import Foundation

/// 作者公开资料模型，兼容驼峰与下划线字段。
struct User: Decodable, Equatable, Hashable {
    let uid: String?
    let uniqueId: String?
    let shortId: String?
    let nickname: String?
    let signature: String?
    let avatarThumb: UrlModel?
    let avatarMedium: UrlModel?
    let avatarLarger: UrlModel?
    let followerCount: Int?
    let fansCount: Int?
    let followingCount: Int?
    let gender: Int?
    let city: String?
    let isVerified: Bool?

    var displayName: String {
        nickname ?? uniqueId ?? shortId ?? "未知作者"
    }

    var preferredAvatar: UrlModel? {
        avatarLarger ?? avatarMedium ?? avatarThumb
    }

    private enum CodingKeys: String, CodingKey {
        case uid
        case uniqueId
        case uniqueIdSnake = "unique_id"
        case shortId
        case shortIdSnake = "short_id"
        case nickname
        case signature
        case avatarThumb
        case avatarThumbSnake = "avatar_thumb"
        case avatarMedium
        case avatarMediumSnake = "avatar_medium"
        case avatarLarger
        case avatarLargerSnake = "avatar_larger"
        case followerCount
        case followerCountSnake = "follower_count"
        case fansCount
        case fansCountSnake = "fans_count"
        case followingCount
        case followingCountSnake = "following_count"
        case gender
        case city
        case isVerified
        case isVerifiedSnake = "is_verified"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        self.uid = Self.string(c, .uid)
        self.uniqueId = Self.string(c, .uniqueId)
            ?? Self.string(c, .uniqueIdSnake)
        self.shortId = Self.string(c, .shortId)
            ?? Self.string(c, .shortIdSnake)
        self.nickname = try c.decodeIfPresent(String.self, forKey: .nickname)
        self.signature = try c.decodeIfPresent(String.self, forKey: .signature)

        self.avatarThumb = try c.decodeIfPresent(UrlModel.self, forKey: .avatarThumb)
            ?? c.decodeIfPresent(UrlModel.self, forKey: .avatarThumbSnake)
        self.avatarMedium = try c.decodeIfPresent(UrlModel.self, forKey: .avatarMedium)
            ?? c.decodeIfPresent(UrlModel.self, forKey: .avatarMediumSnake)
        self.avatarLarger = try c.decodeIfPresent(UrlModel.self, forKey: .avatarLarger)
            ?? c.decodeIfPresent(UrlModel.self, forKey: .avatarLargerSnake)

        self.followerCount = Self.integer(c, .followerCount)
            ?? Self.integer(c, .followerCountSnake)
        self.fansCount = Self.integer(c, .fansCount)
            ?? Self.integer(c, .fansCountSnake)
        self.followingCount = Self.integer(c, .followingCount)
            ?? Self.integer(c, .followingCountSnake)
        self.gender = Self.integer(c, .gender)
        self.city = try c.decodeIfPresent(String.self, forKey: .city)
        self.isVerified = Self.boolean(c, .isVerified)
            ?? Self.boolean(c, .isVerifiedSnake)
    }

    private static func string(
        _ c: KeyedDecodingContainer<CodingKeys>,
        _ key: CodingKeys
    ) -> String? {
        if let value = try? c.decode(String.self, forKey: key) {
            return value
        }
        if let value = try? c.decode(Int64.self, forKey: key) {
            return String(value)
        }
        return nil
    }

    private static func integer(
        _ c: KeyedDecodingContainer<CodingKeys>,
        _ key: CodingKeys
    ) -> Int? {
        if let value = try? c.decode(Int.self, forKey: key) {
            return value
        }
        if let value = try? c.decode(String.self, forKey: key) {
            return Int(value)
        }
        return nil
    }

    private static func boolean(
        _ c: KeyedDecodingContainer<CodingKeys>,
        _ key: CodingKeys
    ) -> Bool? {
        if let value = try? c.decode(Bool.self, forKey: key) {
            return value
        }
        if let value = try? c.decode(Int.self, forKey: key) {
            return value != 0
        }
        return nil
    }
}
