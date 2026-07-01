import Foundation

// Mirrors Android CommonRepository.kt.
final class CommonRepository {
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

    func getTshirtColors() async -> [TshirtColors]? {
        do {
            let response = try await api.getTshirtColors(token: bearer())
            return response.data
        } catch {
            print("getTshirtColors error: \(error.localizedDescription)")
            return nil
        }
    }

    func getSettingData() async -> SettingDto? {
        do {
            let response = try await api.getSettingData(token: bearer())
            return response.data
        } catch {
            print("getSettingData error: \(error.localizedDescription)")
            return nil
        }
    }

    func getEventData() async -> [EventDto]? {
        do {
            let response = try await api.getEventsErrors(token: bearer())
            return response.data
        } catch {
            print("getEventData error: \(error.localizedDescription)")
            return nil
        }
    }
}
