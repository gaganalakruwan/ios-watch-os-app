import SwiftUI

// Mirrors Android HomeComponent — page with GOAL / YELLOW / RED action buttons.
struct MatchDetailsActionPage: View {
    let viewModel: MatchDetailsViewModel
    let isHomeTeam: Bool
    let onAfterSubmit: () -> Void

    @Environment(AppStore.self) private var appStore
    @State private var showNamePicker = false
    @State private var selectedAction: ActionType?

    private var matchTeam: MatchTeamDto? {
        isHomeTeam ? appStore.allMatchData?.homeTeam : appStore.allMatchData?.awayTeam
    }

    private var fixtureTeam: TeamDto? {
        isHomeTeam ? appStore.selectedFixture?.homeTeam : appStore.selectedFixture?.awayTeam
    }

    var body: some View {
        ZStack {
            VStack(spacing: 5) {
                Text(viewModel.shortenTeamName(fixtureTeam?.name))
                    .font(.system(size: 14))
                    .foregroundStyle(.cyan)
                    .padding(.bottom, 8)

                HStack {
                    ActionItemView(
                        label: "GOAL",
                        labelColor: .cyan,
                        icon: { Image(systemName: "soccerball").font(.system(size: 28)) }
                    ) {
                        selectedAction = .goal
                        showNamePicker = true
                    }
                }

                HStack(spacing: 20) {
                    ActionItemView(
                        label: "YELLOW",
                        labelColor: .yellow,
                        icon: { CardShape(color: .yellow) }
                    ) {
                        selectedAction = .yellow
                        showNamePicker = true
                    }

                    ActionItemView(
                        label: "RED",
                        labelColor: .red,
                        icon: { CardShape(color: .red) }
                    ) {
                        selectedAction = .red
                        showNamePicker = true
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .sheet(isPresented: $showNamePicker) {
            NamePickerView(players: matchTeam?.players ?? []) { player in
                showNamePicker = false
                let type: Int
                switch selectedAction {
                case .goal: type = 1
                case .yellow: type = 2
                case .red: type = 3
                case .none: return
                }
                Task {
                    await viewModel.addEvents(
                        player: player,
                        selectType: type,
                        matchTeam: fixtureTeam,
                        fixtureId: appStore.selectedFixture?.id ?? 0,
                        appointmentId: appStore.selectedAppointment?.id ?? 0,
                        isHomeTeam: isHomeTeam
                    )
                    onAfterSubmit()
                }
            }
        }
    }
}

// Yellow/red card visual replacement for Android XML drawables.
struct CardShape: View {
    let color: Color

    var body: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(color)
            .frame(width: 22, height: 30)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.black.opacity(0.3), lineWidth: 1)
            )
    }
}
