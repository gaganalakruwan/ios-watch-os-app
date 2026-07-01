import Foundation

// Mirrors Android ApiService. Each method is a typed endpoint.
protocol APIServiceProtocol {
    func getAppointments(token: String, year: String, month: String, page: Int) async throws -> AppointmentResponse
    func getFixturesByAppointmentId(token: String, appointmentId: Int) async throws -> PitchResponse
    func getMatchDetails(token: String, appointmentId: Int, fixtureId: Int) async throws -> MatchDetailsResponse
    func postMatchDetails(token: String, appointmentId: Int, fixtureId: Int, request: MatchDetailsRequest) async throws -> PostMatchDetailsResponse
    func getTshirtColors(token: String) async throws -> TshirtResponse
    func getSettingData(token: String) async throws -> SettingResponse
    func getEventsErrors(token: String) async throws -> EventResponse
}

final class APIService: APIServiceProtocol {
    static let shared = APIService()

    private let client: APIClient

    init(client: APIClient = .shared) {
        self.client = client
    }

    func getAppointments(token: String, year: String, month: String, page: Int) async throws -> AppointmentResponse {
        try await client.request(
            path: "referee/appointments/\(year)/\(month)",
            method: .get,
            query: ["page": String(page)],
            headers: authHeader(token)
        )
    }

    func getFixturesByAppointmentId(token: String, appointmentId: Int) async throws -> PitchResponse {
        try await client.request(
            path: "referee/appointment/\(appointmentId)/fixtures",
            method: .get,
            headers: authHeader(token)
        )
    }

    func getMatchDetails(token: String, appointmentId: Int, fixtureId: Int) async throws -> MatchDetailsResponse {
        try await client.request(
            path: "referee/appointment/\(appointmentId)/fixture/\(fixtureId)",
            method: .get,
            headers: authHeader(token)
        )
    }

    func postMatchDetails(
        token: String,
        appointmentId: Int,
        fixtureId: Int,
        request: MatchDetailsRequest
    ) async throws -> PostMatchDetailsResponse {
        try await client.request(
            path: "referee/appointment/\(appointmentId)/fixture/\(fixtureId)",
            method: .post,
            headers: authHeader(token),
            body: request
        )
    }

    func getTshirtColors(token: String) async throws -> TshirtResponse {
        try await client.request(
            path: "base/kits",
            method: .get,
            headers: authHeader(token)
        )
    }

    func getSettingData(token: String) async throws -> SettingResponse {
        try await client.request(
            path: "referee/settings",
            method: .get,
            headers: authHeader(token)
        )
    }

    func getEventsErrors(token: String) async throws -> EventResponse {
        try await client.request(
            path: "fixture/events/1",
            method: .get,
            headers: authHeader(token)
        )
    }

    private func authHeader(_ token: String) -> [String: String] {
        ["Authorization": token]
    }
}
