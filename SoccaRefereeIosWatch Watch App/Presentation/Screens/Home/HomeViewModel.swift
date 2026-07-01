import Foundation
import Observation

// Mirrors Android HomeViewModel.kt.
@Observable
final class HomeViewModel {
    var appointments: [Appointment] = []
    var isLoading: Bool = false
    var isMoreLoading: Bool = false
    var message: String?

    private var currentPage = 1
    private var totalPages = 1
    private var isLastPage = false

    private let repository: AppointmentRepository
    private let commonRepository: CommonRepository
    private let appStore: AppStore
    private let tokenStore: TokenStore

    init(
        appStore: AppStore,
        repository: AppointmentRepository = AppointmentRepository(),
        commonRepository: CommonRepository = CommonRepository(),
        tokenStore: TokenStore = .shared
    ) {
        self.appStore = appStore
        self.repository = repository
        self.commonRepository = commonRepository
        self.tokenStore = tokenStore
    }

    func fetchAppointments(isFirstLoad: Bool = true) async {
        if isMoreLoading || (isLastPage && !isFirstLoad) { return }

        if isFirstLoad {
            isLoading = true
            currentPage = 1
            isLastPage = false
            appointments = []
        } else {
            isMoreLoading = true
        }
        message = nil

        let calendar = Calendar.current
        let now = Date()
        let year = String(calendar.component(.year, from: now))
        let month = String(format: "%02d", calendar.component(.month, from: now))

        // TODO: switch back to `year` once the laptop/simulator clock is correct.
        let response = await repository.getAppointments(year: "2026", month: month, page: currentPage)

        if let response, response.status {
            let data = response.data
            let all = data.appointments
            print(all)
            if !all.isEmpty {
                let incomplete = all.filter { !$0.isCompleted }
                print("📅 page \(currentPage)/\(data.pagination.totalPages): total=\(all.count), incomplete=\(incomplete.count)")
                appointments += incomplete
                totalPages = data.pagination.totalPages
                isLastPage = currentPage >= totalPages
                currentPage += 1

                if isFirstLoad && incomplete.isEmpty {
                    message = "No upcoming appointments"
                }
            } else if isFirstLoad {
                message = "No appointments today"
            }
        } else if isFirstLoad {
            message = "No appointments found"
        }

        if isFirstLoad {
            if let userId = decodeUserId(getUserToken()) {
                tokenStore.saveUserId(userId)
            }
        }

        isLoading = false
        isMoreLoading = false
    }

    func fetchTshirtColors() async {
        if let result = await commonRepository.getTshirtColors() {
            appStore.setTshirtColors(result)
        }
    }

    func fetchSettingData() async {
        if let result = await commonRepository.getSettingData() {
            appStore.setSettingData(result)
        }
    }

    func fetchEventErrorsData() async {
        if let result = await commonRepository.getEventData() {
            appStore.setEventErrorsData(result)
        }
    }
    
    func getUserToken() -> String? {
    let token="eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJodHRwczovL2Rldi5sZWlzdXJlbGVhZ3Vlcy5uZXQvYXBpL2xvZ2luIiwiaWF0IjoxNzc5NDM1MjQ5LCJleHAiOjE3ODIwMjcyNDksIm5iZiI6MTc3OTQzNTI0OSwianRpIjoiVzYyQWZKZjJnbDNhTFhVUiIsInN1YiI6IjE0MiIsInBydiI6IjA4NGZhZjRiYWM3YTAxZmRkMTBjYmYzZTNhNjRhYjU0ZDliM2E5YWIiLCJyb2xlcyI6WyJSZWZlcmVlIl0sInJvbGVfaWRzIjpbMTddLCJ1c2VyX2lkIjoxNDJ9.r5rLEb7H672Tw9Uq3VuQZR6T3DaZP_xSP8YMinxcc4A"
        
//        let token=tokenStore.getToken()
        
        return token
    }

    // MARK: - Helpers

    // Decodes the "user_id" claim from a JWT payload (mirrors Android decodeUserId).
    private func decodeUserId(_ token: String?) -> String? {
        guard let token else { return nil }
        let parts = token.split(separator: ".")
        guard parts.count >= 2 else { return nil }
        let payload = String(parts[1])
        guard let data = base64UrlDecode(payload) else { return nil }
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        if let value = json["user_id"] as? String, !value.isEmpty { return value }
        if let number = json["user_id"] as? NSNumber { return number.stringValue }
        return nil
    }

    private func base64UrlDecode(_ value: String) -> Data? {
        var base64 = value
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        while base64.count % 4 != 0 { base64 += "=" }
        return Data(base64Encoded: base64)
    }
}
