
import Foundation

/// 视频媒体模型，兼容驼峰与下划线 JSON 字段。
struct Video: Decodable, Equatable, Hashable {
    let cover: UrlModel?
    let dynamicCover: UrlModel?
    let originCover: UrlModel?
    let playAddr: VideoUrlModel?
    let downloadAddr: UrlModel?
    let newDownloadAddr: UrlModel?
    let hasWaterMark: Bool?
    let width: Int?
    let height: Int?
    let videoLength: Int?
    let ratio: String?

    var preferredCover: UrlModel? {
        dynamicCover ?? cover ?? originCover
    }

    private enum CodingKeys: String, CodingKey {
        case cover
        case dynamicCover
        case dynamicCoverSnake = "dynamic_cover"
        case originCover
        case originCoverSnake = "origin_cover"
        case playAddr
        case playAddrSnake = "play_addr"
        case downloadAddr
        case downloadAddrSnake = "download_addr"
        case newDownloadAddr
        case newDownloadAddrSnake = "new_download_addr"
        case hasWaterMark
        case hasWaterMarkSnake = "has_watermark"
        case width
        case height
        case videoLength
        case videoLengthSnake = "video_length"
        case ratio
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        self.cover = try c.decodeIfPresent(UrlModel.self, forKey: .cover)

        self.dynamicCover = try c.decodeIfPresent(
            UrlModel.self, forKey: .dynamicCover
        ) ?? c.decodeIfPresent(
            UrlModel.self, forKey: .dynamicCoverSnake
        )

        self.originCover = try c.decodeIfPresent(
            UrlModel.self, forKey: .originCover
        ) ?? c.decodeIfPresent(
            UrlModel.self, forKey: .originCoverSnake
        )

        self.playAddr = try c.decodeIfPresent(
            VideoUrlModel.self, forKey: .playAddr
        ) ?? c.decodeIfPresent(
            VideoUrlModel.self, forKey: .playAddrSnake
        )

        self.downloadAddr = try c.decodeIfPresent(
            UrlModel.self, forKey: .downloadAddr
        ) ?? c.decodeIfPresent(
            UrlModel.self, forKey: .downloadAddrSnake
        )

        self.newDownloadAddr = try c.decodeIfPresent(
            UrlModel.self, forKey: .newDownloadAddr
        ) ?? c.decodeIfPresent(
            UrlModel.self, forKey: .newDownloadAddrSnake
        )

        self.hasWaterMark = Self.decodeBool(c, .hasWaterMark)
            ?? Self.decodeBool(c, .hasWaterMarkSnake)

        self.width = Self.decodeInt(c, .width)
        self.height = Self.decodeInt(c, .height)

        self.videoLength = Self.decodeInt(c, .videoLength)
            ?? Self.decodeInt(c, .videoLengthSnake)

        self.ratio = try c.decodeIfPresent(String.self, forKey: .ratio)
    }

    private static func decodeInt(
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

    private static func decodeBool(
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
