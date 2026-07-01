import SwiftUI

// Mirrors Android MatchEvents.kt.
struct MatchEventsScreen: View {
    @Environment(AppStore.self) private var appStore
    @State private var viewModel: MatchEventsViewModel?

    let onNavigateBack: () -> Void

    private var sortedEvents: [SingleFixtureDto] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'000Z'"
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.locale = Locale(identifier: "en_US_POSIX")

        return appStore.allFixtureEvents.sorted { lhs, rhs in
            if (lhs.type == 4) != (rhs.type == 4) { return lhs.type == 4 }
            if lhs.eventTime.period != rhs.eventTime.period {
                return lhs.eventTime.period > rhs.eventTime.period
            }
            if lhs.eventTime.time != rhs.eventTime.time {
                return lhs.eventTime.time > rhs.eventTime.time
            }
            let dateA = formatter.date(from: lhs.createdAt)
            let dateB = formatter.date(from: rhs.createdAt)
            switch (dateA, dateB) {
            case let (a?, b?): return a > b
            case (nil, _?): return false
            case (_?, nil): return true
            default: return false
            }
        }
    }

    var body: some View {
        AppTheme {
            ScrollView {
                LazyVStack(spacing: 4) {
                    ZStack {
                        HStack {
                            Button(action: onNavigateBack) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(Color.appWhite)
                                    .padding(6)
                            }
                            .buttonStyle(.plain)
                            Spacer()
                        }
                        Text("Events")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Color.appWhite)
                    }
                    .padding(.vertical, 8)

                    if let viewModel {
                        ForEach(Array(sortedEvents.enumerated()), id: \.offset) { _, event in
                            EventRowView(
                                event: event,
                                appStore: appStore,
                                viewModel: viewModel
                            )
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .task {
            if viewModel == nil { viewModel = MatchEventsViewModel(appStore: appStore) }
        }
        .toolbar(.hidden,for: .navigationBar)
    }
}

struct EventRowView: View {
    let event: SingleFixtureDto
    let appStore: AppStore
    let viewModel: MatchEventsViewModel

    private var player: PlayerDto? {
        let matchData = appStore.allMatchData
        let players: [PlayerDto]?
        if event.teamId == matchData?.homeTeam.id {
            players = matchData?.homeTeam.players
        } else if event.teamId == matchData?.awayTeam.id {
            players = matchData?.awayTeam.players
        } else {
            players = nil
        }
        return players?.first { $0.id == event.playerId }
    }

    private var kitId: Int? {
        if event.teamId == appStore.allMatchData?.homeTeam.id {
            return appStore.allMatchData?.homeTeam.kitId
        } else if event.teamId == appStore.allMatchData?.awayTeam.id {
            return appStore.allMatchData?.awayTeam.kitId
        }
        return nil
    }

    private var iconName: String {
        switch event.type {
        case 1: return "goal_event"
        case 2: return "yellow_card_event"
        case 4: return "panelty_event"
        default: return "red_card_event"
        }
    }

    private var displayName: String {
        if event.playerId == nil { return "Unknown Player" }
        let first = player?.name.firstName ?? ""
        let last = player?.name.lastName ?? ""
        return "\(first) \(last)"
    }

    var body: some View {
        HStack {
            Image(iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
                .padding(.leading, 5)

            Text(displayName)
                .foregroundStyle(Color.appWhite)
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)

            ZStack {
                Circle()
                    .fill(Color.appRed)
                    .frame(width: 35, height: 35)
                Text(event.playerId == nil ? "N/A" : "\(player?.shirtNo ?? 0)")
                    .foregroundStyle(Color.appWhite)
                    .font(.system(size: 10))
            }
        }
        .padding(.horizontal, 2)
        .padding(.vertical, 3)
        .background(Color.appWhite.opacity(0.07))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(viewModel.getTeamColor(kitId), lineWidth: 2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .padding(.horizontal, 10)
    }
}
