import SwiftUI

struct TodayEmptyView: View {
    @EnvironmentObject private var appViewModel: AppViewModel

    var body: some View {
        GeometryReader { proxy in
            let scale = max(min(proxy.size.width / 390, proxy.size.height / 844), 0.01)
            let topBackgroundHeight = proxy.safeAreaInsets.top + (132 * scale)
            let centerGroupY = 422 * scale

            ZStack(alignment: .top) {
                Color(hex: "EEEEEE").ignoresSafeArea()

                Color(hex: "2D2449")
                    .frame(height: topBackgroundHeight)
                    .frame(maxWidth: .infinity, alignment: .top)
                    .ignoresSafeArea(edges: .top)

                header(scale: scale)
                    .frame(maxWidth: .infinity, alignment: .topLeading)

                VStack(spacing: 24 * scale) {
                    Image("Group")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 155 * scale, height: 196 * scale)
                        .shadow(color: .black.opacity(0.25), radius: 4 * scale, y: 4 * scale)

                    Button {
                        appViewModel.openCreatePath()
                    } label: {
                        Text("Create the first path")
                            .font(.system(size: 16 * scale, weight: .semibold))
                            .foregroundStyle(Color(hex: "2D2449"))
                            .frame(width: 334 * scale, height: 50 * scale)
                            .background(
                                RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
                                    .fill(Color(hex: "FFD700"))
                                    .shadow(color: Color(hex: "FFCF2A"), radius: 7.8 * scale)
                            )
                    }
                    .buttonStyle(NestPlainButtonStyle())
                }
                .position(x: proxy.size.width / 2, y: centerGroupY)
            }
        }
    }

    private func header(scale: CGFloat) -> some View {
        HStack(spacing: 8 * scale) {
            Image("🐔")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 50 * scale, height: 50 * scale)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4 * scale) {
                Text(Date.now.nestFormattedDate)
                    .font(.system(size: 16 * scale, weight: .regular))
                    .foregroundStyle(.white)

                Text(Date.nestGreeting)
                    .font(.system(size: 24 * scale, weight: .bold))
                    .foregroundStyle(Color(hex: "FFD700"))
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24 * scale)
        .frame(maxWidth: .infinity, minHeight: 132 * scale, alignment: .leading)
    }
}

#Preview {
    TodayEmptyView()
        .environmentObject(AppViewModel())
}
