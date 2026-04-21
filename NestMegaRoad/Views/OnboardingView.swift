
import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var appViewModel: AppViewModel

    private let baseWidth: CGFloat = 390
    private let baseHeight: CGFloat = 844
    private let features: [(icon: String, title: String)] = [
        ("🗺️", "Structure daily routines"),
        ("✅", "Track habits & rituals"),
        ("💭", "Capture ideas on the go"),
        ("📱", "Works completely offline")
    ]

    var body: some View {
        GeometryReader { proxy in
            let availableWidth = proxy.size.width
            let availableHeight = proxy.size.height
            let scale = min(availableWidth / baseWidth, availableHeight / baseHeight)
            let topInset = max(proxy.safeAreaInsets.top, 8)

            ZStack(alignment: .top) {
                LinearGradient(
                    colors: [
                        Color(hex: "FF1466"),
                        Color(hex: "D4115A"),
                        Color(hex: "2D2449")
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: 36 * scale)

                    ZStack {
                        Circle()
                            .fill(Color(hex: "FFD700"))
                            .frame(width: 128 * scale, height: 128 * scale)
                            .shadow(color: Color(hex: "FFD700").opacity(0.4), radius: 30 * scale, y: 20 * scale)

                        Text("🐔")
                            .font(.system(size: 72 * scale))
                    }

                    Spacer()
                        .frame(height: 20 * scale)

                    Text("Nest Mega\nRoad")
                        .multilineTextAlignment(.center)
                        .font(.system(size: 48 * scale, weight: .bold))
                        .foregroundStyle(.white)
                        .lineSpacing(4 * scale)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .minimumScaleFactor(0.85)

                    Spacer()
                        .frame(height: 10 * scale)

                    Text("Your path. Your thoughts. Your rhythm.")
                        .font(.system(size: 20 * scale, weight: .regular))
                        .foregroundStyle(.white.opacity(0.95))
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 16 * scale)

                    Spacer(minLength: 12 * scale)

                    VStack(spacing: 12 * scale) {
                        ForEach(Array(features.enumerated()), id: \.offset) { _, feature in
                            featureRow(icon: feature.icon, title: feature.title, scale: scale)
                        }
                    }
                    .padding(.horizontal, 24 * scale)

                    Spacer()
                        .frame(height: 40 * scale)

                    Button {
                        appViewModel.completeOnboarding()
                    } label: {
                        Text("Start Your Journey")
                            .font(.system(size: 20 * scale, weight: .semibold))
                            .foregroundStyle(Color(hex: "2D2449"))
                            .multilineTextAlignment(.center)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                            .minimumScaleFactor(0.8)
                            .padding(.horizontal, 16 * scale)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56 * scale)
                            .background(
                                Capsule()
                                    .fill(Color(hex: "FFD700"))
                                    .shadow(color: Color(hex: "FFCF2A").opacity(0.9), radius: 7.8 * scale)
                            )
                    }
                    .buttonStyle(NestPlainButtonStyle())
                    .padding(.horizontal, 24 * scale)
                    .padding(.bottom, max(16 * scale, proxy.safeAreaInsets.bottom))

                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.top, topInset)

                Circle()
                    .fill(.white.opacity(0.08))
                    .frame(width: 84 * scale, height: 84 * scale)
                    .blur(radius: 1.5 * scale)
                    .offset(x: -145 * scale, y: 90 * scale + topInset)
                    .allowsHitTesting(false)

                Circle()
                    .fill(.white.opacity(0.08))
                    .frame(width: 94 * scale, height: 94 * scale)
                    .blur(radius: 1.5 * scale)
                    .offset(x: 154 * scale, y: 130 * scale + topInset)
                    .allowsHitTesting(false)
            }
        }
    }

    private func featureRow(icon: String, title: String, scale: CGFloat) -> some View {
        HStack(alignment: .center, spacing: 14 * scale) {
            RoundedRectangle(cornerRadius: 16 * scale, style: .continuous)
                .fill(.white.opacity(0.1))
                .overlay {
                    RoundedRectangle(cornerRadius: 16 * scale, style: .continuous)
                        .stroke(.white.opacity(0.2), lineWidth: 0.5)
                }
                .frame(width: 50 * scale, height: 50 * scale)
                .overlay {
                    Text(icon)
                        .font(.system(size: 24 * scale))
                }

            Text(title)
                .font(.system(size: 16 * scale, weight: .medium))
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .minimumScaleFactor(0.88)
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16 * scale)
        .frame(height: 74 * scale, alignment: .center)
        .background(
            RoundedRectangle(cornerRadius: 16 * scale, style: .continuous)
                .fill(.white.opacity(0.1))
                .overlay {
                    RoundedRectangle(cornerRadius: 16 * scale, style: .continuous)
                        .stroke(.white.opacity(0.2), lineWidth: 0.5)
                }
        )
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppViewModel())
}
