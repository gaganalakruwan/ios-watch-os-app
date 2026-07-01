import SwiftUI

// Mirrors Android components/FixtureItem.kt.
struct FixtureItemView: View {
    let fixture: FixtureDto
    let onTap: (FixtureDto) -> Void

    var body: some View {
        ZStack(alignment: .top) {
            card

            statusBadge
                .offset(y: -8)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
    }

    private var card: some View {
        Button {
            onTap(fixture)
        } label: {
            HStack(spacing: 6) {
                teamColumn(name: fixture.homeTeam.name, score: fixture.homeTeam.score)
                Text("vs")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.appWhite)
                teamColumn(name: fixture.awayTeam.name, score: fixture.awayTeam.score)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 10)
            .padding(.top, 12)
            .padding(.bottom, 10)
            .background(Color.appWhite.opacity(0.07))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.appWhite.opacity(0.12), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }

    private var statusBadge: some View {
        Text(FixtureStatus.label(for: fixture.status))
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(Color.appBlack)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(FixtureStatus.color(for: fixture.status))
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func teamColumn(name: String?, score: Int) -> some View {
        VStack(spacing: 3) {
            Text(name.shortenedTeamName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.appWhite)
                .multilineTextAlignment(.center)
            Text("\(score)")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.appWhite)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Fixture status helpers

enum FixtureStatus {
    static func label(for status: Int) -> String {
        switch status {
        case 0: return "Upcoming"
        case 1: return "Approved"
        case 2: return "Live"
        case 3: return "Completed"
        case 4: return "Processed"
        default: return ""
        }
    }

    static func color(for status: Int) -> Color {
        switch status {
        case 2: return .appListingRed
        case 0: return .appListingYellow
        default: return .appLightGreen
        }
    }
}

// MARK: - Team name helper

private extension Optional where Wrapped == String {
    var shortenedTeamName: String {
        guard let raw = self?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return self ?? ""
        }
        let words = raw.split(separator: " ", omittingEmptySubsequences: true)
        guard let first = words.first else { return raw }
        let rest = words.dropFirst().compactMap { $0.first?.uppercased() }
        return ([String(first)] + rest).joined(separator: " ")
    }
}
