import SwiftUI

// Mirrors Android Pitch.kt.
struct PitchScreen: View {
    @Environment(AppStore.self) private var appStore
    @State private var viewModel = PitchViewModel()
    @State private var showNoFixturesAlert = false

    let onNavigateToFixtures: () -> Void

    var body: some View {
        AppTheme {
            ZStack {
                content
            }
        }
        .task(id: appStore.selectedAppointment?.id) {
            if let appointment = appStore.selectedAppointment {
                await viewModel.fetchAppointments(appointmentId: appointment.id)
            }
        }
        .alert("No Fixtures", isPresented: $showNoFixturesAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("There is no fixture for this pitch.")
        }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            ProgressView()
        } else if let message = viewModel.message {
            Text(message)
                .foregroundStyle(Color.appWhite)
                .multilineTextAlignment(.center)
                .padding()
        } else {
            pitchList
        }
    }

    private var pitchList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                Text("Pitchs")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.appWhite)
                    .padding(.vertical, 8)

                ForEach(viewModel.pitchData) { pitch in
                    PitchItemView(pitch: pitch) { selected in
                        if selected.fixtures.isEmpty {
                            showNoFixturesAlert = true
                        } else {
                            appStore.setSelectedPitch(selected)
                            onNavigateToFixtures()
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    PitchScreen(onNavigateToFixtures: {})
        .environment(AppStore())
}
