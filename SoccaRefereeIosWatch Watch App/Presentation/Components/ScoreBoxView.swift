import SwiftUI

// Mirrors Android ScoreBox — team name + tshirt + score.
struct ScoreBoxView: View {
    let title: String
    let isHomeTeam: Bool
    let teamColor: Color
    let score: String
    let onTap: () -> Void
    let onLongPress: () -> Void

    var body: some View {
        VStack(spacing: 5) {
            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(Color.appWhite)
                .lineLimit(1)
                .truncationMode(.tail)

            HStack(spacing: 6) {
                if isHomeTeam {
                    tshirt
                }
                Text(score)
                    .font(.system(size: 18))
                    .foregroundStyle(Color.appWhite)
                if !isHomeTeam {
                    tshirt
                }
            }
            .padding(.vertical, 5)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 14)
        .padding(.vertical, 4)
        .background(Color.appWhite.opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .onTapGesture(perform: onTap)
        .onLongPressGesture(perform: onLongPress)
    }

    private var tshirt: some View {
        Image("blue")
            .resizable()
            .renderingMode(.template)
            .scaledToFit()
            .frame(width: 20, height: 20)
            .foregroundStyle(teamColor)
    }
}
