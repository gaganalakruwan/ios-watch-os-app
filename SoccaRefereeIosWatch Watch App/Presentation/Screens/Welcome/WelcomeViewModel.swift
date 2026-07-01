import Foundation
import Observation

// Equivalent of WelcomeViewModel.kt in Android
@Observable
final class WelcomeViewModel {
    var connectionStatus: String = "Press connect button to connect with mobile app"
    var isLoading: Bool = false

    private let connectivity = PhoneConnectivityManager.shared
    private let tokenStore = TokenStore.shared

    init() {
        connectivity.activate()
    }

    // Equivalent of requestTokenFromPhone() in Android WelcomeViewModel
    func requestTokenFromPhone(onSuccess: @escaping () -> Void) {
        isLoading = true
        connectionStatus = "Connecting..."

        connectivity.onTokenReceived = { [weak self] token in
            self?.onTokenReceived(token, onSuccess: onSuccess)
        }

        connectivity.requestTokenFromPhone()
    }

    // Equivalent of onTokenReceived() in Android WelcomeViewModel
    func onTokenReceived(_ token: String, onSuccess: () -> Void) {
        isLoading = false
        if token == "NO_TOKEN" || token == "PHONE_NOT_REACHABLE" {
            connectionStatus = token == "NO_TOKEN"
                ? "Not logged in on phone. Please login first."
                : "Phone not reachable. Check Bluetooth."
        } else {
            tokenStore.saveToken(token)
            if let userId = decodeUserId(from: token) {
                tokenStore.saveUserId(userId)
            }
            connectionStatus = "Connected ✅"
            onSuccess()
        }
    }

    // Equivalent of decodeUserId() in Android WelcomeViewModel
    private func decodeUserId(from token: String) -> String? {
        let parts = token.split(separator: ".")
        guard parts.count >= 2 else { return nil }
        var base64 = String(parts[1])
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        let remainder = base64.count % 4
        if remainder > 0 { base64 += String(repeating: "=", count: 4 - remainder) }
        guard let data = Data(base64Encoded: base64),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let userId = json["user_id"] as? String, !userId.isEmpty else { return nil }
        return userId
    }
}
