
import Foundation

/// 视频播放地址模型，兼容驼峰与下划线字段。
struct VideoUrlModel: Decodable, Equatable, Hashable {
    let uri: String?
    let urlList: [String]?
    let width: Int?
    let height: Int?
    let ratio: String?
    let sourceId: String?
    let vr: Bool?

    var firstURL: URL? {
        guard let raw = urlList?.first(where: {
            guard let url = URL(string: $0) else { return false }
            return url.scheme == "https" || url.scheme == "http"
        }) else {
            return nil
        }
        return URL(string: raw)
    }

    private enum CodingKeys: String, CodingKey {
        case uri
        case urlList
        case urlListSnake = "url_list"
        case width
        case height
        case ratio
        case sourceId
        case sourceIdSnake = "source_id"
        case vr
    }

    init(
        uri: String?,
        urlList: [String]?,
        width: Int?,
        height: Int?,
        ratio: String?,
        sourceId: String?,
        vr: Bool?
    ) {
        self.uri = uri
        self.urlList = urlList
        self.width = width
        self.height = height
        self.ratio = ratio
        self.sourceId = sourceId
        self.vr = vr
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        self.uri = try c.decodeIfPresent(String.self, forKey: .uri)
        self.width = try c.decodeIfPresent(Int.self, forKey: .width)
        self.height = try c.decodeIfPresent(Int.self, forKey: .height)
        self.ratio = try c.decodeIfPresent(String.self, forKey: .ratio)
        self.sourceId = try c.decodeIfPresent(String.self, forKey: .sourceId)
            ?? c.decodeIfPresent(String.self, forKey: .sourceIdSnake)
        self.vr = try c.decodeIfPresent(Bool.self, forKey: .vr)

        self.urlList = try c.decodeIfPresent([String].self, forKey: .urlList)
            ?? c.decodeIfPresent([String].self, forKey: .urlListSnake)
    }
}
