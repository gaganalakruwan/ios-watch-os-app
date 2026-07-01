import Foundation
import WatchConnectivity

// Equivalent of WearMessageSender + WearMessageListener on Android.
// Singleton that manages WCSession for the Watch app.
final class PhoneConnectivityManager: NSObject, WCSessionDelegate {

    static let shared = PhoneConnectivityManager()

    var onTokenReceived: ((String) -> Void)?

    private var pendingTokenRequest = false

    private override init() { super.init() }

    func activate() {
        guard WCSession.isSupported() else {
            print("❌ WCSession not supported on this device")
            return
        }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // Equivalent of sendMessage(node.id, "/get-token", ByteArray(0)) in Android
    func requestTokenFromPhone() {
        let session = WCSession.default
        print("ℹ️ WCSession state — activation: \(session.activationState.rawValue), reachable: \(session.isReachable), companionInstalled: \(session.isCompanionAppInstalled)")

        guard session.activationState == .activated else {
            print("⏳ WCSession not yet activated — queuing request")
            pendingTokenRequest = true
            return
        }
        sendGetTokenMessage()
    }

    private func sendGetTokenMessage() {
        let session = WCSession.default
        guard session.isReachable else {
            print("❌ Phone not reachable (isCompanionAppInstalled: \(session.isCompanionAppInstalled))")
            DispatchQueue.main.async {
                self.onTokenReceived?("PHONE_NOT_REACHABLE")
            }
            return
        }
        session.sendMessage(
            ["path": "/get-token"],
            replyHandler: nil,
            errorHandler: { error in
                print("❌ Failed to send /get-token: \(error)")
            }
        )
        print("✅ /get-token sent to phone")
    }

    // MARK: - WCSessionDelegate

    // Equivalent of the MessageClient.OnMessageReceivedListener in Android WelcomeScreen
    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let path = message["path"] as? String, path == "/token-response",
              let token = message["token"] as? String else { return }
        print("📥 Token received from phone: \(token)")
        DispatchQueue.main.async {
            self.onTokenReceived?(token)
        }
    }

    func session(_ session: WCSession,
                 activationDidCompleteWith activationState: WCSessionActivationState,
                 error: Error?) {
        if let error {
            print("❌ WCSession activation error: \(error)")
        }
        print("✅ WCSession activated: state=\(activationState.rawValue), reachable=\(session.isReachable), companionInstalled=\(session.isCompanionAppInstalled)")

        if activationState == .activated && pendingTokenRequest {
            pendingTokenRequest = false
            sendGetTokenMessage()
        }
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        print("ℹ️ Reachability changed: \(session.isReachable)")
    }
}
