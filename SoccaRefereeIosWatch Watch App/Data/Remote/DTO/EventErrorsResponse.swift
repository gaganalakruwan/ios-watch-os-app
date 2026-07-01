import Foundation

struct EventResponse: Codable {
    @FlexibleBool var status: Bool
    let data: [EventDto]
}

struct EventDto: Codable {
    let value: Int
    let type: String
    let translationKey: String
    let label: String
    let points: Int
    let reasons: [ReasonsDto]?
    let fineBands: [FineBandsDto]?
    let banPeriods: [BanPeriods]?
}

struct ReasonsDto: Codable, Identifiable {
    let id: Int
    let name: String
    let url: String
}

struct FineBandsDto: Codable, Identifiable {
    let id: Int
    let name: String
    let url: String
    let cost: String
}

struct BanPeriods: Codable, Identifiable {
    let id: Int
    let name: String
    let url: String
}
