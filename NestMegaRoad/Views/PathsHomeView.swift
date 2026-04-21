import SwiftUI

private enum PathsSegment: String, CaseIterable {
    case all = "All"
    case walks = "Walks"
    case rituals = "Rituals"
    case habits = "Habits"
}

struct PathsHomeView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    @State private var selectedSegment: PathsSegment = .all
    @State private var openPathID: UUID?

    private var filteredPaths: [PathModel] {
        let base: [PathModel]
        switch selectedSegment {
        case .all:
            base = appViewModel.paths
        case .walks:
            base = appViewModel.paths.filter { $0.type == .walk }
        case .rituals:
            base = appViewModel.paths.filter { $0.type == .ritual }
        case .habits:
            base = appViewModel.paths.filter { $0.type == .habit }
        }
        return base.sorted(by: { $0.createdAt < $1.createdAt })
    }

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width / 390, proxy.size.height / 844)
            let headerHeight = proxy.safeAreaInsets.top + (118 * scale)

            let horizontalInset = 24 * scale * 2
            let scrollHorizontalBleed = 10 * scale
            let pathCardWidth = max(
                260 * scale,
                proxy.size.width - horizontalInset - scrollHorizontalBleed * 2
            )
            let pathCardHeight = 96 * scale

            ZStack(alignment: .top) {
                Color.white.ignoresSafeArea()

                Color(hex: "2D2449")
                    .frame(height: headerHeight)
                    .frame(maxWidth: .infinity, alignment: .top)
                    .ignoresSafeArea(edges: .top)

                VStack(spacing: 0) {
                    header(scale: scale)

                    VStack(spacing: 16 * scale) {
                        segmentedControl(scale: scale)
                            .padding(.top, 16 * scale)

                        if filteredPaths.isEmpty {
                            emptyState(scale: scale)
                        } else {
                            ScrollView(showsIndicators: false) {
                                VStack(spacing: 12 * scale) {
                                    ForEach(filteredPaths) { path in
                                        swipeablePathCard(
                                            path,
                                            scale: scale,
                                            cardWidth: pathCardWidth,
                                            cardHeight: pathCardHeight
                                        )
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, scrollHorizontalBleed)
                                .padding(.top, 8 * scale)
                                .padding(.bottom, 120 * scale)
                            }
                        }
                    }
                    .padding(.horizontal, 24 * scale)
                }
            }
            .onChange(of: appViewModel.swipePanelDismissGeneration) { _ in
                openPathID = nil
            }
        }
    }

    private func header(scale: CGFloat) -> some View {
        ZStack {
            HStack {
                HStack(spacing: 8 * scale) {
                    Image("Frame 2")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 50 * scale, height: 50 * scale)

                    Text("My Paths")
                        .font(.system(size: 24 * scale, weight: .bold))
                        .foregroundStyle(Color(hex: "FFD700"))
                }

                Spacer(minLength: 0)

                Button {
                    appViewModel.openCreatePath()
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "FFD700"))
                            .frame(width: 40 * scale, height: 40 * scale)
                            .shadow(color: Color(hex: "FFD700").opacity(0.75), radius: 1 * scale)

                        Image(systemName: "plus")
                            .font(.system(size: 12 * scale, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .buttonStyle(NestPlainButtonStyle())
            }
        }
        .padding(.horizontal, 24 * scale)
        .frame(maxWidth: .infinity, minHeight: 118 * scale)
    }

    private func segmentedControl(scale: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8 * scale, style: .continuous)
                .fill(Color(hex: "F0F0F4"))

            HStack(spacing: 0) {
                ForEach(Array(PathsSegment.allCases.enumerated()), id: \.offset) { idx, segment in
                    Button {
                        selectedSegment = segment
                    } label: {
                        ZStack {
                            if selectedSegment == segment {
                                RoundedRectangle(cornerRadius: 7 * scale, style: .continuous)
                                    .fill(Color(hex: "FF1466"))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 7 * scale, style: .continuous)
                                            .stroke(Color.black.opacity(0.04), lineWidth: 0.5 * scale)
                                    )
                                    .shadow(color: .black.opacity(0.12), radius: 8 * scale, y: 3 * scale)
                                    .shadow(color: .black.opacity(0.04), radius: 1 * scale, y: 3 * scale)
                            }

                            Text(segment.rawValue)
                                .font(.system(size: 10 * scale, weight: .regular))
                                .foregroundStyle(selectedSegment == segment ? .white : .black)
                        }
                        .frame(width: 76.5 * scale, height: 28 * scale)
                    }
                    .buttonStyle(NestPlainButtonStyle())

                    if idx < PathsSegment.allCases.count - 1 {
                        Rectangle()
                            .fill(Color(red: 60 / 255, green: 60 / 255, blue: 67 / 255).opacity(0.36))
                            .frame(width: 0.5 * scale, height: 16 * scale)
                            .opacity(selectedSegment == segment || selectedSegment == PathsSegment.allCases[idx + 1] ? 0 : 1)
                    }
                }
            }
            .padding(2 * scale)
        }
        .frame(width: 310 * scale, height: 32 * scale)
    }

    private func pathCard(_ path: PathModel, scale: CGFloat, cardWidth: CGFloat, cardHeight: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 24 * scale, style: .continuous)
            .fill(.white)
            .shadow(color: Color(hex: "2D2449").opacity(0.3), radius: 4 * scale)
            .frame(width: cardWidth, height: cardHeight)
            .overlay(
                HStack(alignment: .top, spacing: 10 * scale) {
                    RoundedRectangle(cornerRadius: 14 * scale, style: .continuous)
                        .fill(Color(hex: "2D2449"))
                        .frame(width: 56 * scale, height: 56 * scale)
                        .overlay(
                            Image(pathAssetName(for: path.type))
                                .resizable()
                                .scaledToFit()
                                .frame(width: 38 * scale, height: 38 * scale)
                        )
                        .padding(.top, 10 * scale)

                    VStack(alignment: .leading, spacing: 4 * scale) {
                        HStack(spacing: 8 * scale) {
                            Text(path.title.uppercased())
                                .font(.system(size: 15 * scale, weight: .semibold))
                                .foregroundStyle(Color(hex: "2D2449"))
                                .lineLimit(1)

                            Text(path.type.rawValue)
                                .font(.system(size: 8 * scale, weight: .regular))
                                .foregroundStyle(Color(hex: "FF1466"))
                                .padding(.horizontal, 4 * scale)
                                .frame(height: 14 * scale)
                                .background(
                                    RoundedRectangle(cornerRadius: 5 * scale, style: .continuous)
                                        .fill(Color(hex: "2D2449").opacity(0.1))
                                )
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Text(path.description.isEmpty ? defaultDescription(for: path) : path.description)
                            .font(.system(size: 11 * scale, weight: .regular))
                            .foregroundStyle(Color(hex: "6B6B80"))
                            .lineLimit(2)

                        HStack(spacing: 4 * scale) {
                            Image("Layer_1")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 14 * scale, height: 14 * scale)

                            Text("\(path.steps.count) steps")
                                .font(.system(size: 11 * scale, weight: .regular))
                                .foregroundStyle(Color(hex: "6B6B80"))
                        }
                    }
                    .padding(.top, 12 * scale)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Spacer(minLength: 0)

                    VStack(alignment: .trailing, spacing: 8 * scale) {
                        if path.isPinned {
                            Text("Pinned")
                                .font(.system(size: 8 * scale, weight: .regular))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 4 * scale)
                                .frame(height: 14 * scale)
                                .background(
                                    RoundedRectangle(cornerRadius: 5 * scale, style: .continuous)
                                        .fill(Color(hex: "FF1466"))
                                )
                        } else {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14 * scale, weight: .semibold))
                                .foregroundStyle(Color(hex: "6B6B80"))
                        }
                    }
                    .padding(.top, 10 * scale)
                }
                .padding(.horizontal, 18 * scale)
            )
    }

    private func swipeablePathCard(_ path: PathModel, scale: CGFloat, cardWidth: CGFloat, cardHeight: CGFloat) -> some View {
        SwipeablePathCardRow(
            scale: scale,
            cardWidth: cardWidth,
            cardHeight: cardHeight,
            isOpen: Binding(
                get: { openPathID == path.id },
                set: { openPathID = $0 ? path.id : nil }
            ),
            onEditTap: {
                appViewModel.openEditPath(path)
                openPathID = nil
            },
            onDeleteTap: {
                appViewModel.deletePath(path.id)
                openPathID = nil
            },
            content: { pathCard(path, scale: scale, cardWidth: cardWidth, cardHeight: cardHeight) }
        )
        .onTapGesture {
            NestButtonSound.playTap()
            if path.isPinned {
                appViewModel.startSession(for: path)
            } else {
                appViewModel.openEditPath(path)
            }
        }
    }

    private func pathAssetName(for type: PathType) -> String {
        switch type {
        case .walk:
            return "Capa_1_1"
        case .ritual:
            return "Frame"
        case .habit:
            return "🪺"
        }
    }

    private func defaultDescription(for path: PathModel) -> String {
        switch path.type {
        case .walk:
            return "Start the day with fresh air"
        case .ritual:
            return "Peaceful evening reflection"
        case .habit:
            return "Drink water throughout the day"
        }
    }

    private func emptyState(scale: CGFloat) -> some View {
        VStack(spacing: 16 * scale) {
            Spacer(minLength: 60 * scale)

            Image("Group")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 120 * scale, height: 150 * scale)

            Text("No paths in this section")
                .font(.system(size: 20 * scale, weight: .semibold))
                .foregroundStyle(Color(hex: "2D2449"))

            Button {
                appViewModel.openCreatePath()
            } label: {
                Text("Create a path")
                    .font(.system(size: 16 * scale, weight: .semibold))
                    .foregroundStyle(Color(hex: "2D2449"))
                    .frame(width: 294 * scale, height: 36 * scale)
                    .background(
                        RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
                            .fill(Color(hex: "FFD700"))
                            .shadow(color: Color(hex: "FFCF2A"), radius: 7.8 * scale)
                    )
            }
            .buttonStyle(NestPlainButtonStyle())

            Spacer()
        }
    }
}

private struct SwipeablePathCardRow<Content: View>: View {
    let scale: CGFloat
    let cardWidth: CGFloat
    let cardHeight: CGFloat
    @Binding var isOpen: Bool
    let onEditTap: () -> Void
    let onDeleteTap: () -> Void
    @ViewBuilder let content: () -> Content

    @State private var dragOffset: CGFloat = 0

    var body: some View {
        let actionWidth = 30 * scale
        let gap = 12 * scale
        let actionGap = 8 * scale
        let collapseDistance = max((actionWidth * 2) + actionGap + gap, 1)
        let restingOffset = isOpen ? -collapseDistance : 0
        let currentOffset = dragOffset == 0 ? restingOffset : dragOffset
        let progress = min(1, max(0, -currentOffset / collapseDistance))

        return ZStack(alignment: .trailing) {
            HStack(spacing: actionGap) {
                Button(action: onEditTap) {
                    RoundedRectangle(cornerRadius: 6 * scale, style: .continuous)
                        .fill(Color(hex: "FFD700"))
                        .frame(width: actionWidth, height: actionWidth)
                        .overlay(
                            Image(systemName: "square.and.pencil")
                                .font(.system(size: 16 * scale, weight: .medium))
                                .foregroundStyle(Color(hex: "2D2449"))
                        )
                }
                .buttonStyle(NestPlainButtonStyle())

                Button(action: onDeleteTap) {
                    RoundedRectangle(cornerRadius: 6 * scale, style: .continuous)
                        .fill(Color(hex: "FF1466"))
                        .frame(width: actionWidth, height: actionWidth)
                        .overlay(
                            Image(systemName: "trash")
                                .font(.system(size: 16 * scale, weight: .medium))
                                .foregroundStyle(.white)
                        )
                }
                .buttonStyle(NestPlainButtonStyle())
            }
            .padding(.trailing, 0)
            .opacity(progress)
            .allowsHitTesting(progress > 0.95)

            content()
                .frame(width: cardWidth, height: cardHeight)
                .offset(x: currentOffset)
                .gesture(
                    DragGesture(minimumDistance: 8)
                        .onChanged { value in
                            let base = isOpen ? -collapseDistance : 0
                            let proposed = base + value.translation.width
                            dragOffset = min(0, max(-collapseDistance, proposed))
                        }
                        .onEnded { value in
                            let base = isOpen ? -collapseDistance : 0
                            let final = base + value.translation.width
                            let shouldOpen = final < -(collapseDistance * 0.45)
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                                isOpen = shouldOpen
                                dragOffset = shouldOpen ? -collapseDistance : 0
                            }
                        }
                )
        }
        .frame(width: cardWidth, height: cardHeight, alignment: .leading)
        .animation(.spring(response: 0.25, dampingFraction: 0.9), value: dragOffset)
        .onChange(of: isOpen) { open in
            if !open {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                    dragOffset = 0
                }
            }
        }
    }
}

#Preview {
    PathsHomeView()
        .environmentObject(AppViewModel())
}
