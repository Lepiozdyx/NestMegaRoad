import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var appViewModel: AppViewModel

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width / 390, proxy.size.height / 844)
            let barHeight = 83 * scale

            ZStack(alignment: .bottom) {
                Color(hex: "EEEEEE")
                    .ignoresSafeArea()

                currentTabContent()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.bottom, barHeight)
                .onChange(of: appViewModel.selectedTab) { _ in
                    appViewModel.dismissSwipePanels()
                }
                .onChange(of: appViewModel.showingPathEditor) { isShowing in
                    if !isShowing { appViewModel.dismissSwipePanels() }
                }
                .onChange(of: appViewModel.showingQuickNote) { isShowing in
                    if !isShowing { appViewModel.dismissSwipePanels() }
                }
                .fullScreenCover(isPresented: $appViewModel.showingPathEditor) {
                    CreatePathView()
                        .environmentObject(appViewModel)
                }
                .fullScreenCover(isPresented: $appViewModel.showingQuickNote) {
                    QuickNoteView()
                        .environmentObject(appViewModel)
                }

                tabBar(scale: scale)
                .frame(height: barHeight)
                .shadow(color: .black.opacity(0.25), radius: 4 * scale, x: 0, y: -1 * scale)
            }
        }
    }

    private func tabBar(scale: CGFloat) -> some View {
        ZStack {
            Color(hex: "2D2449")
                .ignoresSafeArea(edges: .bottom)
            HStack(spacing: 0) {
                ForEach(AppTab.allCases, id: \.self) { tab in
                    tabBarButton(tab: tab, scale: scale)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 8 * scale)
        }
    }

    @ViewBuilder
    private func currentTabContent() -> some View {
        switch appViewModel.selectedTab {
        case .today:
            TodayHomeView()
        case .paths:
            PathsHomeView()
        case .archive:
            ArchiveHomeView()
        }
    }

    private func tabBarButton(tab: AppTab, scale: CGFloat) -> some View {
        let isSelected = appViewModel.selectedTab == tab

        return Button {
            appViewModel.selectedTab = tab
        } label: {
            VStack(spacing: 2 * scale) {
                RoundedRectangle(cornerRadius: 4 * scale, style: .continuous)
                    .fill(isSelected ? Color(hex: "FFD700") : .white.opacity(0.10))
                    .frame(width: 36 * scale, height: 36 * scale)
                    .overlay {
                        Image(tab.fallbackIcon)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 24 * scale, height: 24 * scale)
                            .clipShape(RoundedRectangle(cornerRadius: 2 * scale, style: .continuous))
                            .frame(width: 36 * scale, height: 36 * scale)
                    }

                Text(tab.title)
                    .font(.system(size: 10 * scale, weight: .medium))
                    .foregroundStyle(isSelected ? Color(hex: "FFD700") : .white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .frame(width: 37 * scale)
            .contentShape(Rectangle())
        }
        .buttonStyle(NestPlainButtonStyle())
    }
}

#Preview {
    MainTabView()
        .environmentObject(AppViewModel())
}
