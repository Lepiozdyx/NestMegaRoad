import SwiftUI

struct TodayJourneyCompletedView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    let path: PathModel
    let session: SessionModel

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width / 390, proxy.size.height / 844)
            let topBackgroundHeight = proxy.safeAreaInsets.top + (144 * scale)

            ZStack(alignment: .top) {
                Color.white.ignoresSafeArea()

                Color(hex: "2D2449")
                    .frame(height: topBackgroundHeight)
                    .frame(maxWidth: .infinity, alignment: .top)
                    .ignoresSafeArea(edges: .top)

                VStack(spacing: 0) {
                    header(scale: scale)

                    Text("Completion Date: \((session.finishedAt ?? session.startedAt).nestArchiveDate)")
                        .font(.system(size: 16 * scale, weight: .semibold))
                        .foregroundStyle(Color(hex: "FF1466"))
                        .padding(.top, 16 * scale)

                    VStack(spacing: 12 * scale) {
                        ForEach(Array(path.steps.enumerated()), id: \.element.id) { index, step in
                            journeyStep(index: index + 1, title: step.title, scale: scale)
                        }
                    }
                    .padding(.top, 16 * scale)
                }
                .padding(.horizontal, 24 * scale)
            }
        }
    }

    private func header(scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 8 * scale) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 22 * scale, weight: .regular))
                    .foregroundStyle(.white)
                    .frame(width: 18 * scale, height: 24 * scale)
                    .onTapGesture {
                        NestButtonSound.playTap()
                        appViewModel.closeTodayJourney()
                    }

                Image("Capa_1_1")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50 * scale, height: 50 * scale)

                VStack(alignment: .leading, spacing: 4 * scale) {
                    Text(path.title)
                        .font(.system(size: 24 * scale, weight: .bold))
                        .foregroundStyle(Color(hex: "FFD700"))

                    Text("Completed")
                        .font(.system(size: 16 * scale, weight: .regular))
                        .foregroundStyle(.white)
                }

                Spacer(minLength: 0)

                Text("\(path.steps.count)/\(path.steps.count)")
                    .font(.system(size: 16 * scale, weight: .regular))
                    .foregroundStyle(.white)
                    .padding(.top, 10 * scale)
            }
            .frame(height: 52 * scale, alignment: .bottom)

            ZStack(alignment: .leading) {
                Capsule(style: .continuous)
                    .fill(Color(hex: "F0F0F4"))
                    .frame(height: 8 * scale)

                Capsule(style: .continuous)
                    .fill(Color(hex: "FF1466"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 8 * scale)
            }
            .padding(.top, 12 * scale)
        }
        .padding(.top, 16 * scale)
        .padding(.bottom, 16 * scale)
        .frame(maxWidth: .infinity, minHeight: 144 * scale, alignment: .bottomLeading)
    }

    private func journeyStep(index: Int, title: String, scale: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
            .fill(.white)
            .shadow(color: Color(hex: "2D2449").opacity(0.25), radius: 4 * scale)
            .frame(height: 56 * scale)
            .overlay(
                HStack(spacing: 8 * scale) {
                    Circle()
                        .fill(Color(hex: "FF1466"))
                        .frame(width: 28 * scale, height: 28 * scale)
                        .overlay(
                            Text("\(index)")
                                .font(.system(size: 13 * scale, weight: .semibold))
                                .foregroundStyle(.white)
                        )

                    Text(title)
                        .font(.system(size: 13 * scale, weight: .medium))
                        .foregroundStyle(Color(hex: "2D2449"))
                        .strikethrough(true, color: Color(hex: "2D2449"))

                    Spacer(minLength: 0)

                    Circle()
                        .fill(Color(hex: "10B981"))
                        .frame(width: 24 * scale, height: 24 * scale)
                        .overlay(
                            Image(systemName: "checkmark")
                                .font(.system(size: 12 * scale, weight: .bold))
                                .foregroundStyle(.white)
                        )
                }
                .padding(.horizontal, 12 * scale)
            )
    }
}

