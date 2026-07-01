import Foundation

struct TshirtResponse: Codable {
    @FlexibleBool var status: Bool
    let data: [TshirtColors]
}

struct TshirtColors: Codable, Identifiable {
    let id: Int
    let name: String
    let hex: String
}
