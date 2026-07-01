import SwiftUI

// Mirrors Android MatchDetails.kt — 3-page horizontal pager.
struct MatchDetailsScreen: View {
    @Environment(AppStore.self) private var appStore
    @State private var viewModel: MatchDetailsViewModel?
    @State private var currentPage: Int = 1

    let onNavigateToMatchEvents: () -> Void
    let onNavigateBack: () -> Void

    var body: some View {
        AppTheme {
            ZStack {
                if let viewModel {
                    let isMatchOver = viewModel.matchCurrentState == 1 || viewModel.matchCurrentState == 4
                    if isMatchOver {
                        MatchDetailsMainPage(
                            viewModel: viewModel,
                            onBack: onNavigateBack,
                            onTapHomeTeam: {},
                            onTapAwayTeam: {},
                            onLongPress: onNavigateToMatchEvents
                        )
                    } else {
                        TabView(selection: $currentPage) {
                            MatchDetailsActionPage(
                                viewModel: viewModel,
                                isHomeTeam: true,
                                onAfterSubmit: { withAnimation { currentPage = 1 } }
                            )
                            .tag(0)

                            MatchDetailsMainPage(
                                viewModel: viewModel,
                                onBack: onNavigateBack,
                                onTapHomeTeam: {
                                    if viewModel.currentTime != 0 {
                                        withAnimation { currentPage = 0 }
                                    }
                                },
                                onTapAwayTeam: {
                                    if viewModel.currentTime != 0 {
                                        withAnimation { currentPage = 2 }
                                    }
                                },
                                onLongPress: onNavigateToMatchEvents
                            )
                            .tag(1)

                            MatchDetailsActionPage(
                                viewModel: viewModel,
                                isHomeTeam: false,
                                onAfterSubmit: { withAnimation { currentPage = 1 } }
                            )
                            .tag(2)
                        }
                        .tabViewStyle(.page)
                    }
                }
            }
        }
        .task {
            if viewModel == nil {
                let vm = MatchDetailsViewModel(appStore: appStore)
                viewModel = vm
                if let appointment = appStore.selectedAppointment, let fixture = appStore.selectedFixture {
                    await vm.fetchMatchDetails(appointmentId: appointment.id, fixtureId: fixture.id)
                }
            }
        }
        .onChange(of: viewModel?.navigateBack ?? false) { _, navigate in
            if navigate { onNavigateBack() }
        }
    }
}

#Preview {
    MatchDetailsScreen(onNavigateToMatchEvents: {}, onNavigateBack: {})
        .environment(AppStore())
}
