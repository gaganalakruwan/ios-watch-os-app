import SwiftUI

// Player selection sheet — mirrors Android NamePicker.
struct NamePickerView: View {
    let players: [PlayerDto]
    let onSelect: (PlayerDto) -> Void
    @Environment(\.dismiss) private var dismiss

    private var sortedPlayers: [PlayerDto] {
        let sorted = players.sorted { ($0.shirtNo) < ($1.shirtNo) }
        let unknown = PlayerDto(
            id: nil,
            shirtNo: 0,
            name: PlayerNameDto(firstName: "Unknown", lastName: "Player")
        )
        return [unknown] + sorted
    }

    var body: some View {
        AppTheme {
            VStack(spacing: 0) {
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(Array(sortedPlayers.enumerated()), id: \.offset) { _, player in
                            playerRow(player)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.top, 8)
                }

                Button(action: { dismiss() }) {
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

    private func playerRow(_ player: PlayerDto) -> some View {
        HStack {
            Text("\(player.name.firstName) \(player.name.lastName)")
                .foregroundStyle(Color.appWhite)
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)

            ZStack {
                Circle()
                    .fill(Color.appRed)
                    .frame(width: 35, height: 35)
                Text(player.id == nil ? "N/A" : "\(player.shirtNo)")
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
            onSelect(player)
            dismiss()
        }
    }
}
