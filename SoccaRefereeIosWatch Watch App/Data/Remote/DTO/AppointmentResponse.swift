import Foundation

struct AppointmentResponse: Codable {
    @FlexibleBool var status: Bool
    let data: AppointmentData
}

struct AppointmentData: Codable {
    let appointments: [Appointment]
    let pagination: PaginationAll
}

struct Appointment: Codable, Identifiable {
    let id: Int
    let venue: Venue
    let startTime: String
    let endTime: String
    let type: AppointmentType
    @FlexibleBool var isCompleted: Bool
    let referees: [AppointmentReferee]
}

struct Venue: Codable {
    let name: String
}

struct AppointmentType: Codable {
    let id: Int
    let name: String
    let label: String
    let translationKey: String
}

struct AppointmentReferee: Codable, Identifiable {
    let id: Int
    let photo: String
    let refereeType: Int
    let name: AppointmentRefereeName
}

struct AppointmentRefereeName: Codable {
    let firstName: String
    let lastName: String
}

struct PaginationAll: Codable {
    let currentPage: Int
    let perPage: Int
    let total: Int
    let totalPages: Int
    let nextPage: String?
    let prevPage: String?
    let focusedPage: String?
}
