import SwiftUI

// Mirrors Android Fixtures.kt — just reads selectedPitch.fixtures from AppStore.
struct FixturesScreen: View {
    @Environment(AppStore.self) private var appStore

    let onNavigateToMatchDetails: () -> Void

    var body: some View {
        AppTheme {
            ScrollView {
                LazyVStack(spacing: 0) {
                    Text("Fixtures")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.appWhite)
                        .padding(.vertical, 8)

                    ForEach(appStore.selectedPitch?.fixtures ?? []) { fixture in
                        FixtureItemView(fixture: fixture) { selected in
                            appStore.setSelectedFixture(selected)
                            onNavigateToMatchDetails()
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

#Preview {
    FixturesScreen(onNavigateToMatchDetails: {})
        .environment(AppStore())
}
