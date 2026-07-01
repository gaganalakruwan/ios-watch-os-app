import Foundation

// Persistent local storage — equivalent of Android TokenManager + DataStore.
// Backed by UserDefaults. Survives app restarts.
final class TokenStore {
    static let shared = TokenStore()

    private enum Keys {
        static let token = "auth_token"
        static let userId = "user_id"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - Save

    func saveTokenAndUserId(token: String, userId: String) {
        defaults.set(token, forKey: Keys.token)
        defaults.set(userId, forKey: Keys.userId)
    }

    func saveToken(_ token: String) {
        defaults.set(token, forKey: Keys.token)
    }

    func saveUserId(_ userId: String) {
        defaults.set(userId, forKey: Keys.userId)
    }

    // MARK: - Read

    func getToken() -> String? {
        defaults.string(forKey: Keys.token)
    }

    func getUserId() -> String? {
        defaults.string(forKey: Keys.userId)
    }

    // MARK: - Clear

    func clearAll() {
        defaults.removeObject(forKey: Keys.token)
        defaults.removeObject(forKey: Keys.userId)
    }
}
