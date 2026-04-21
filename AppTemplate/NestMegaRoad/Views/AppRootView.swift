import SwiftUI


struct AppRootView: View {
    @StateObject private var appViewModel = AppViewModel()

    var body: some View {
        Group {
            if appViewModel.didCompleteOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .environmentObject(appViewModel)
    }
}

#Preview {
    AppRootView()
}
