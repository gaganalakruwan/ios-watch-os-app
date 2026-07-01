import SwiftUI

// Mirrors Android Home.kt.
struct HomeScreen: View {
    @Environment(AppStore.self) private var appStore
    @State private var viewModel: HomeViewModel?

    let onNavigateToPitch: () -> Void

    var body: some View {
        AppTheme {
            ZStack {
                if let viewModel {
                    content(viewModel: viewModel)
                }
            }
        }
        .task {
            if viewModel == nil {
                let vm = HomeViewModel(appStore: appStore)
                viewModel = vm
                await vm.fetchAppointments(isFirstLoad: true)
                await vm.fetchSettingData()
                await vm.fetchTshirtColors()
                await vm.fetchEventErrorsData()
            }
        }
    }

    @ViewBuilder
    private func content(viewModel: HomeViewModel) -> some View {
        if viewModel.isLoading {
            ProgressView()
        } else if let message = viewModel.message {
            Text(message)
                .foregroundStyle(Color.appWhite)
                .multilineTextAlignment(.center)
                .padding()
        } else {
            appointmentList(viewModel: viewModel)
        }
    }

    private func appointmentList(viewModel: HomeViewModel) -> some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                Text("Appointments")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.appWhite)
                    .padding(.vertical, 8)

                ForEach(viewModel.appointments) { appointment in
                    AppointmentItemView(appointment: appointment) { selected in
                        appStore.setSelectedAppointment(selected)
                        onNavigateToPitch()
                    }
                    .onAppear {
                        if appointment.id == viewModel.appointments.last?.id {
                            Task { await viewModel.fetchAppointments(isFirstLoad: false) }
                        }
                    }
                }

                if viewModel.isMoreLoading {
                    ProgressView()
                        .padding(10)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    HomeScreen(onNavigateToPitch: {})
        .environment(AppStore())
}
