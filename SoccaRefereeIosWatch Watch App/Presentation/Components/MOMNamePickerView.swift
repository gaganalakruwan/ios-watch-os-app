import SwiftUI

// Man-of-the-match picker — mirrors Android MOMNamePicker.
struct MOMNamePickerView: View {
    let viewModel: MatchDetailsViewModel
    let onDismiss: () -> Void

    @Environment(AppStore.self) private var appStore

    private var allPlayers: [PlayerUI] {
        var result: [PlayerUI] = []
        if let home = appStore.allMatchData?.homeTeam, let away = appStore.allMatchData?.awayTeam {
            result += home.players.map {
                PlayerUI(
                    id: $0.id, shirtNo: $0.shirtNo, name: $0.name,
                    isHomeTeam: true, kitIdColor: home.kitId, teamId: home.id
                )
            }
            result += away.players.map {
                PlayerUI(
                    id: $0.id, shirtNo: $0.shirtNo, name: $0.name,
                    isHomeTeam: false, kitIdColor: away.kitId, teamId: away.id
                )
            }
        }
        return result
    }

    var body: some View {
        AppTheme {
            VStack(spacing: 0) {
                ScrollView {
                    LazyVStack(spacing: 6) {
                        Text("Man of the match")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.appWhite)
                            .padding(.vertical, 8)

                        ForEach(Array(allPlayers.enumerated()), id: \.offset) { _, player in
                            playerRow(player)
                        }
                    }
                    .padding(.horizontal, 10)
                }

                Button(action: onDismiss) {
                    Text("Close")
                        .foregroundStyle(Color.appButtonText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background(Color.appPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 10)
                .padding(.bottom, 8)
            }
        }
    }

    private func playerRow(_ player: PlayerUI) -> some View {
        HStack {
            Text("\(player.name.firstName) \(player.name.lastName)")
                .foregroundStyle(Color.appWhite)
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)

            ZStack {
                Circle()
                    .fill(Color.appRed)
                    .frame(width: 35, height: 35)
                Text("\(player.shirtNo)")
                    .foregroundStyle(Color.appWhite)
                    .font(.system(size: 10))
            }
        }
        .background(Color.appWhite.opacity(0.07))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.appPrimary.opacity(0.2), lineWidth: 2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .contentShape(Rectangle())
        .onTapGesture {
            viewModel.setMOM(player)
            onDismiss()
        }
    }
}
