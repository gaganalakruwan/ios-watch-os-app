import SwiftUI

// Equivalent of Android SoccaRefereeWatchTheme — wraps content in app-wide styling.
struct AppTheme<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .background(Color.appBackground.ignoresSafeArea())
            .foregroundStyle(Color.appWhite)
            .tint(Color.appPrimary)
    }
}
