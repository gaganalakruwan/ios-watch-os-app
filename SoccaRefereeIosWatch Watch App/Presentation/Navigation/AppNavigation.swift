import SwiftUI

// Root navigation container — equivalent of Android AppNavHost.
struct AppNavigation: View {
    @State private var path: [AppRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            WelcomeScreen(onNavigateToHome: {
                path.append(.home)
            })
            .navigationDestination(for: AppRoute.self) { route in
                destination(for: route)
            }
        }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .home:
            HomeScreen(onNavigateToPitch: { path.append(.pitch) })
        case .pitch:
            PitchScreen(onNavigateToFixtures: { path.append(.fixtures) })
        case .fixtures:
            FixturesScreen(onNavigateToMatchDetails: { path.append(.matchDetails) })
        case .matchDetails:
            MatchDetailsScreen(
                onNavigateToMatchEvents: { path.append(.matchEvents) },
                onNavigateBack: { if !path.isEmpty { path.removeLast() } }
            )
        case .matchEvents:
            MatchEventsScreen(onNavigateBack: {
                if !path.isEmpty { path.removeLast() }
            })
        }
    }
}
