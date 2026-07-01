import SwiftUI

// Equivalent of WelcomeScreen.kt in Android (Wear Compose)
struct WelcomeScreen: View {
    @State private var viewModel = WelcomeViewModel()
    let onNavigateToHome: () -> Void

    var body: some View {
        AppTheme {
            ScrollView {
                VStack(spacing: 10) {
                    Text("Welcome to Socca Referee")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.appWhite)
                        .multilineTextAlignment(.center)

                    Text(viewModel.connectionStatus)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.appWhite.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.top, 10)

                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(Color.appWhite)
                    } else {
                        Button(action: {
                            // Equivalent of onClick = { viewModel.requestTokenFromPhone() }
                            viewModel.requestTokenFromPhone {
                                onNavigateToHome()
                            }
                        }) {
                            Text("Connect")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color.appBlack)
                                .frame(width: 100, height: 30)
                                .background(Color.appPrimary)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                        .padding(.vertical, 10)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 8)
            }
        }
    }
}

#Preview {
    WelcomeScreen(onNavigateToHome: {})
}
