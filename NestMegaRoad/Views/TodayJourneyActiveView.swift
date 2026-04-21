import SwiftUI

struct TodayJourneyActiveView: View {

    private static let headerIconAssetName = "Capa_1_1"

    @EnvironmentObject private var appViewModel: AppViewModel
    let path: PathModel
    let session: SessionModel

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width / 390, proxy.size.height / 844)
            let headerPanelHeight = 144 * scale
            let topBackgroundHeight = proxy.safeAreaInsets.top + headerPanelHeight

            ZStack(alignment: .top) {
                Color.white.ignoresSafeArea()

                Color(hex: "2D2449")
                    .frame(height: topBackgroundHeight)
                    .frame(maxWidth: .infinity, alignment: .top)
                    .ignoresSafeArea(edges: .top)

                VStack(spacing: 0) {
                    header(scale: scale, panelHeight: headerPanelHeight)

                    VStack(spacing: 12 * scale) {
                        ForEach(Array(path.steps.enumerated()), id: \.element.id) { index, step in
                            journeyStep(
                                index: index + 1,
                                step: step,
                                isCompleted: session.completedStepIDs.contains(step.id),
                                scale: scale
                            )
                        }
                    }
                    .padding(.top, max(0, 16 * scale - 15))

                    Button {
                        appViewModel.openQuickNote(context: .current)
                    } label: {
                        HStack(spacing: 5 * scale) {
                            Image("two__ton")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 13 * scale, height: 13 * scale)

                            Text("Add a quick note")
                                .font(.system(size: 16 * scale, weight: .semibold))
                                .foregroundStyle(.white)
                        }
                        .frame(width: 310 * scale, height: 52 * scale)
                        .background(
                            RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
                                .fill(Color(hex: "FF1466"))
                                .shadow(color: Color(hex: "FF1466"), radius: 7.8 * scale)
                        )
                    }
                    .buttonStyle(NestPlainButtonStyle())
                    .padding(.top, 16 * scale)

                    Spacer(minLength: 0)

                    Button {
                        appViewModel.finishSession(session.id)
                    } label: {
                        Text("Finish the journey")
                            .font(.system(size: 16 * scale, weight: .semibold))
                            .foregroundStyle(Color(hex: "2D2449"))
                            .frame(width: 310 * scale, height: 52 * scale)
                            .background(
                                RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
                                    .fill(Color(hex: "FFD700"))
                                    .shadow(color: Color(hex: "FFCF2A"), radius: 7.8 * scale)
                            )
                    }
                    .buttonStyle(NestPlainButtonStyle())
                    .padding(.bottom, 103 * scale)
                }
                .padding(.top, proxy.safeAreaInsets.top)
                .padding(.horizontal, 24 * scale)
            }
        }
    }

    private func header(scale: CGFloat, panelHeight: CGFloat) -> some View {
        let completedCount = session.completedStepIDs.count

        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 8 * scale) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 24 * scale, weight: .regular))
                    .foregroundStyle(.white)
                    .frame(width: 18 * scale, height: 24 * scale)
                    .onTapGesture {
                        NestButtonSound.playTap()
                        appViewModel.closeTodayJourney()
                    }

                Image(Self.headerIconAssetName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50 * scale, height: 50 * scale)

                VStack(alignment: .leading, spacing: 4 * scale) {
                    Text(path.title)
                        .font(.system(size: 24 * scale, weight: .bold))
                        .foregroundStyle(Color(hex: "FFD700"))

                    Text("\(completedCount) of \(path.steps.count) steps completed")
                        .font(.system(size: 16 * scale, weight: .regular))
                        .foregroundStyle(.white)
                }

                Spacer(minLength: 0)
            }
            .frame(height: 52 * scale, alignment: .center)

            GeometryReader { barProxy in
                let barW = max(0, barProxy.size.width)
                let denom = CGFloat(max(path.steps.count, 1))
                let fillW = barW * CGFloat(completedCount) / denom
                let safeFill = fillW.isFinite ? fillW : 0
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(Color(hex: "F0F0F4"))

                    Capsule(style: .continuous)
                        .fill(Color(hex: "FFD700"))
                        .frame(width: max(8 * scale, safeFill))
                }
            }
            .frame(height: 8 * scale)
            .padding(.top, 12 * scale + 5)
        }
        .frame(maxWidth: .infinity, minHeight: panelHeight, alignment: .topLeading)
        .offset(y: -15)
    }

    private func journeyStep(index: Int, step: PathStep, isCompleted: Bool, scale: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
            .fill(.white)
            .shadow(color: Color(hex: "2D2449").opacity(0.25), radius: 4 * scale)
            .frame(height: 56 * scale)
            .overlay(
                HStack(spacing: 8 * scale) {
                    Circle()
                        .fill(isCompleted ? Color(hex: "FF1466") : Color(hex: "F0F0F4"))
                        .frame(width: 28 * scale, height: 28 * scale)
                        .overlay(
                            Text("\(index)")
                                .font(.system(size: 13 * scale, weight: .semibold))
                                .foregroundStyle(isCompleted ? .white : Color(hex: "2D2449"))
                        )

                    Text(step.title)
                        .font(.system(size: 13 * scale, weight: .medium))
                        .foregroundStyle(Color(hex: "2D2449"))
                        .strikethrough(isCompleted, color: Color(hex: "2D2449"))

                    Spacer(minLength: 0)

                    Circle()
                        .fill(isCompleted ? Color(hex: "10B981") : Color(hex: "F0F0F4"))
                        .frame(width: 24 * scale, height: 24 * scale)
                        .overlay(
                            Group {
                                if isCompleted {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 12 * scale, weight: .bold))
                                        .foregroundStyle(.white)
                                }
                            }
                        )
                }
                .padding(.horizontal, 12 * scale)
            )
            .onTapGesture {
                NestButtonSound.playTap()
                appViewModel.toggleStep(step.id, in: session.id)
            }
    }
}

