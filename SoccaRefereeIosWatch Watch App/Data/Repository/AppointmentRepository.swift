import Foundation

// Mirrors Android AppointmentRepository.kt.
final class AppointmentRepository {
    private let api: APIServiceProtocol
    private let tokenStore: TokenStore

    init(api: APIServiceProtocol = APIService.shared, tokenStore: TokenStore = .shared) {
        self.api = api
        self.tokenStore = tokenStore
    }

    // TODO: remove the static fallback once the Welcome → Connect flow fetches a real token from the phone.
    private func getToken() -> String? {
        if let token = tokenStore.getToken() {
            return token
        } else {
            return "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJodHRwczovL2Rldi5sZWlzdXJlbGVhZ3Vlcy5uZXQvYXBpL2xvZ2luIiwiaWF0IjoxNzc5NDQzNDIzLCJleHAiOjE3ODIwMzU0MjMsIm5iZiI6MTc3OTQ0MzQyMywianRpIjoiSURjaTM5RFc4aml2czQ3bCIsInN1YiI6IjE0MiIsInBydiI6IjA4NGZhZjRiYWM3YTAxZmRkMTBjYmYzZTNhNjRhYjU0ZDliM2E5YWIiLCJyb2xlcyI6WyJSZWZlcmVlIl0sInJvbGVfaWRzIjpbMTddLCJ1c2VyX2lkIjoxNDJ9.HZQC6qGnC8v1KXFklBZ1d0Wl7bVLn7QnapKAY9vd1Bk"
        }
    }

    private func bearer() -> String {
        "Bearer \(getToken() ?? "")"
    }

    func getAppointments(year: String, month: String, page: Int) async -> AppointmentResponse? {
        do {
            return try await api.getAppointments(
                token: bearer(),
                year: year,
                month: month,
                page: page
            )
        } catch {
            print("getAppointments error: \(error.localizedDescription)")
            return nil
        }
    }

    func getPitchData(appointmentId: Int) async -> [PitchDto]? {
        do {
            let response = try await api.getFixturesByAppointmentId(
                token: bearer(),
                appointmentId: appointmentId
            )
            return response.data
        } catch {
            print("getPitchData error: \(error.localizedDescription)")
            return nil
        }
    }

    func getMatchDetailsData(appointmentId: Int, fixtureId: Int) async -> MatchDetailsDto? {
        do {
            let response = try await api.getMatchDetails(
                token: bearer(),
                appointmentId: appointmentId,
                fixtureId: fixtureId
            )
            return response.data
        } catch {
            print("getMatchDetailsData error: \(error.localizedDescription)")
            return nil
        }
    }

    func postMatchDetailsData(
        appointmentId: Int,
        fixtureId: Int,
        request: MatchDetailsRequest
    ) async -> MatchDetailsPostResponseDto? {
        do {
            let response = try await api.postMatchDetails(
                token: bearer(),
                appointmentId: appointmentId,
                fixtureId: fixtureId,
                request: request
            )
            return response.data
        } catch {
            print("postMatchDetailsData error: \(error.localizedDescription)")
            return nil
        }
    }
}
