import Foundation

struct SettingResponse: Codable {
    @FlexibleBool var status: Bool
    let data: SettingDto
}

struct SettingDto: Codable {
    let shopUrl: String?
    let aboutUsUrl: String?
    let contactUsUrl: String?
    let currencySymbol: String?
    let countries: [CountriesDto]?
    let clothingSizes: [ClothingDto]?
    let travelDistances: [Int]?
    let sport: SportDto?
}

struct CountriesDto: Codable {
    let key: Int?
    let label: String?
    let translationKey: String?
}

struct ClothingDto: Codable {
    let key: Int?
    let label: String?
    let translationKey: String?
}

struct SportDto: Codable, Identifiable {
    let id: Int
    let name: String
}
