import SwiftUI

// Mirrors Android MainComponent — center page with score boxes, timer, and action button.
struct MatchDetailsMainPage: View {
    let viewModel: MatchDetailsViewModel
    let onBack: () -> Void
    let onTapHomeTeam: () -> Void
    let onTapAwayTeam: () -> Void
    let onLongPress: () -> Void

    @Environment(AppStore.self) private var appStore

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                HStack(spacing: 6) {
                    ScoreBoxView(
                        title: viewModel.shortenTeamName(appStore.selectedFixture?.homeTeam.name),
                        isHomeTeam: true,
                        teamColor: viewModel.getTeamColor(kitId: appStore.allMatchData?.homeTeam.kitId),
                        score: "\(viewModel.homeTeamScore)",
                        onTap: onTapHomeTeam,
                        onLongPress: onLongPress
                    )
                    ScoreBoxView(
                        title: viewModel.shortenTeamName(appStore.selectedFixture?.awayTeam.name),
                        isHomeTeam: false,
                        teamColor: viewModel.getTeamColor(kitId: appStore.allMatchData?.awayTeam.kitId),
                        score: "\(viewModel.awayTeamScore)",
                        onTap: onTapAwayTeam,
                        onLongPress: onLongPress
                    )
                }
            }

            timerOrPeriods
                .padding(.top, 60)

            if viewModel.matchCurrentState != 4 && viewModel.matchCurrentState != 1 {
                bottomButton
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onLongPressGesture(perform: onLongPress)
        .sheet(isPresented: Binding(get: { viewModel.showMOMPicker }, set: { _ in })) {
            MOMNamePickerView(viewModel: viewModel) {
                viewModel.onMOMPickerDismissed()
            }
        }
        .alert(item: confirmDialogBinding) { dialog in
            Alert(
                title: Text(confirmTitle(dialog)),
                primaryButton: .default(Text("OK")) { viewModel.confirmAction() },
                secondaryButton: .cancel { viewModel.dismissConfirmDialog() }
            )
        }
    }

    private var timerOrPeriods: some View {
        Group {
            if viewModel.firstHalfTime != 0 && viewModel.secondHalfTime != 0 {
                periodsView
            } else {
                timerView
            }
        }
    }

    private var periodsView: some View {
        VStack(spacing: 6) {
            HStack {
                Text("1st Half").font(.system(size: 14)).foregroundStyle(Color.appWhite.opacity(0.7))
                Spacer()
                Text("\(viewModel.firstHalfTime)\(viewModel.firstHalfTimeExtra > 0 ? " ' \(viewModel.firstHalfTimeExtra)" : "")")
                    .font(.system(size: 14)).foregroundStyle(Color.appWhite.opacity(0.7))
            }
            HStack {
                Text("2nd Half").font(.system(size: 14)).foregroundStyle(Color.appWhite.opacity(0.7))
                Spacer()
                Text("\(viewModel.secondHalfTime)\(viewModel.secondHalfTimeExtra > 0 ? " ' \(viewModel.secondHalfTimeExtra)" : "")")
                    .font(.system(size: 14)).foregroundStyle(Color.appWhite.opacity(0.7))
            }
        }
        .padding(.horizontal, 20)
    }

    private var timerView: some View {
        let formatted = viewModel.formatTime(viewModel.currentTime)
        return HStack(spacing: 0) {
            Text(formatted.0).font(.system(size: 30)).foregroundStyle(Color.appWhite).lineLimit(1)
            Text(" : ").font(.system(size: 30)).foregroundStyle(Color.appWhite).lineLimit(1)
            Text(formatted.1).font(.system(size: 30)).foregroundStyle(Color.appWhite).lineLimit(1)
        }
        .onTapGesture {
            Task {
                let fixtureId = appStore.selectedFixture?.id ?? 0
                let appointmentId = appStore.selectedAppointment?.id ?? 0
                if viewModel.timeStart == 1 {
                    await viewModel.pauseMatch(fixtureId: fixtureId, appointmentId: appointmentId)
                } else {
                    await viewModel.startMatch(fixtureId: fixtureId, appointmentId: appointmentId)
                }
            }
        }
    }

    private var bottomButton: some View {
        VStack {
            Spacer()
            Button {
                Task {
                    await viewModel.buttonClick(
                        fixtureId: appStore.selectedFixture?.id ?? 0,
                        appointmentId: appStore.selectedAppointment?.id ?? 0
                    )
                }
            } label: {
                Text(viewModel.startButtonText ?? "")
                    .foregroundStyle(Color.appButtonText)
                    .font(.system(size: 12, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(Color.appPrimary)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
        }
    }

    private var confirmDialogBinding: Binding<ConfirmDialogItem?> {
        Binding(
            get: { viewModel.confirmDialog.map(ConfirmDialogItem.init) },
            set: { newValue in if newValue == nil { viewModel.dismissConfirmDialog() } }
        )
    }

    private func confirmTitle(_ dialog: ConfirmDialogItem) -> String {
        switch dialog.value {
        case .firstHalf: return "Do you want to complete 1st half?"
        case .secondHalf: return "Do you want to complete 2nd half?"
        case .match: return "Do you want to complete match?"
        }
    }
}

// Wrapper to make ConfirmDialog Identifiable for .alert(item:).
struct ConfirmDialogItem: Identifiable {
    let value: ConfirmDialog
    var id: String {
        switch value {
        case .firstHalf: return "firstHalf"
        case .secondHalf: return "secondHalf"
        case .match: return "match"
        }
    }
}
