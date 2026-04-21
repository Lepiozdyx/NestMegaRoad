import SwiftUI

struct ArchiveHomeView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    @State private var selectedSegment: ArchiveSegment = .all
    @State private var favoritesOnly = false
    @State private var openCardID: UUID?

    private var groupedItems: [(String, [ArchiveItemViewData])] {
        let items = appViewModel.archiveItems(segment: selectedSegment, favoritesOnly: favoritesOnly)
        let grouped = Dictionary(grouping: items) { Calendar.current.startOfDay(for: $0.date) }

        return grouped
            .keys
            .sorted(by: >)
            .map { date in
                (date.nestArchiveDate, grouped[date] ?? [])
            }
    }

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width / 390, proxy.size.height / 844)
            let topBackgroundHeight = proxy.safeAreaInsets.top + (118 * scale)

            ZStack(alignment: .top) {
                Color(hex: "EEEEEE").ignoresSafeArea()

                Color(hex: "2D2449")
                    .frame(height: topBackgroundHeight)
                    .frame(maxWidth: .infinity, alignment: .top)
                    .ignoresSafeArea(edges: .top)

                VStack(spacing: 0) {
                    header(scale: scale)

                    VStack(spacing: 16 * scale) {
                        segmentedControl(scale: scale)
                            .padding(.top, 16 * scale)

                        favoritesToggle(scale: scale)

                        if groupedItems.isEmpty {
                            Spacer()
                            emptyState(scale: scale, segment: selectedSegment)
                            Spacer()
                        } else {
                            ScrollView(showsIndicators: false) {
                                VStack(alignment: .leading, spacing: 16 * scale) {
                                    ForEach(groupedItems, id: \.0) { section in
                                        Text(section.0)
                                            .font(.system(size: 13 * scale))
                                            .foregroundStyle(Color(hex: "6B6B80"))

                                        ForEach(section.1) { item in
                                            swipeableArchiveCard(item: item, scale: scale)
                                        }
                                    }
                                }
                                .padding(.top, 8 * scale)
                                .padding(.bottom, 120 * scale)
                            }
                        }
                    }
                    .padding(.horizontal, 24 * scale)
                }
            }
            .onChange(of: appViewModel.swipePanelDismissGeneration) { _ in
                openCardID = nil
            }
        }
    }

    private func header(scale: CGFloat) -> some View {
        HStack(spacing: 8 * scale) {
            Image("Frame 1")
                .resizable()
                .scaledToFit()
                .frame(width: 50 * scale, height: 50 * scale)

            Text("Archive")
                .font(.system(size: 24 * scale, weight: .bold))
                .foregroundStyle(Color(hex: "FFD700"))

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24 * scale)
        .frame(maxWidth: .infinity, minHeight: 118 * scale, alignment: .leading)
    }

    private func segmentedControl(scale: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8 * scale, style: .continuous)
                .fill(Color(hex: "E0E0E5"))

            HStack(spacing: 0) {
                ForEach(ArchiveSegment.allCases, id: \.self) { item in
                    Button {
                        selectedSegment = item
                    } label: {
                        ZStack {
                            if selectedSegment == item {
                                RoundedRectangle(cornerRadius: 7 * scale, style: .continuous)
                                    .fill(Color(hex: "FF1466"))
                            }

                            Text(item.rawValue)
                                .font(.system(size: 10 * scale))
                                .foregroundStyle(selectedSegment == item ? .white : .black)
                        }
                        .frame(width: 102 * scale, height: 28 * scale)
                    }
                    .buttonStyle(NestPlainButtonStyle())
                }
            }
            .padding(2 * scale)
        }
        .frame(width: 310 * scale, height: 32 * scale)
    }

    private func favoritesToggle(scale: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
            .fill(.white)
            .shadow(color: Color(hex: "2D2449").opacity(0.25), radius: 4 * scale)
            .frame(height: 56 * scale)
            .overlay(
                HStack {
                    Text("Favorites Only")
                        .font(.system(size: 15 * scale, weight: .medium))
                        .foregroundStyle(Color(hex: "2D2449"))

                    Spacer()

                    Toggle(
                        "",
                        isOn: Binding(
                            get: { favoritesOnly },
                            set: { newValue in
                                NestButtonSound.playTap()
                                favoritesOnly = newValue
                            }
                        )
                    )
                    .labelsHidden()
                    .tint(Color(hex: "FFD700"))
                }
                .padding(.horizontal, 14 * scale)
            )
    }

    private func archiveCard(item: ArchiveItemViewData, scale: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 24 * scale, style: .continuous)
            .fill(.white)
            .shadow(color: Color(hex: "2D2449").opacity(0.3), radius: 4 * scale)
            .frame(height: 80 * scale)
            .overlay(
                HStack(alignment: .top, spacing: 8 * scale) {
                    RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
                        .fill(Color(hex: "2D2449"))
                        .frame(width: 48 * scale, height: 48 * scale)
                        .overlay(
                            Image(item.icon)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 32 * scale, height: 32 * scale)
                        )
                        .padding(.top, 8 * scale)

                    VStack(alignment: .leading, spacing: 2 * scale) {
                        Text(item.title)
                            .font(.system(size: 14 * scale, weight: .semibold))
                            .foregroundStyle(Color(hex: "2D2449"))

                        if let category = item.category {
                            Text(category)
                                .font(.system(size: 10 * scale))
                                .foregroundStyle(Color(hex: "FF1466"))
                        }

                        if !item.noteTags.isEmpty {
                            HStack(spacing: 2 * scale) {
                                ForEach(item.noteTags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.system(size: 8 * scale))
                                        .foregroundStyle(Color(hex: "6B6B80"))
                                        .padding(.horizontal, 8 * scale)
                                        .frame(height: 18 * scale)
                                        .background(Capsule().fill(Color(hex: "F0F0F4")))
                                }
                            }
                        }

                        if let description = item.description {
                            Text(description)
                                .font(.system(size: 10 * scale))
                                .foregroundStyle(Color(hex: "6B6B80"))
                        }
                    }
                    .padding(.top, 10 * scale)

                    Spacer(minLength: 0)

                    VStack(alignment: .trailing, spacing: 8 * scale) {
                        HStack(spacing: 4 * scale) {
                            if let primary = item.primaryTag {
                                archivePill(primary.0, color: primary.1, scale: scale)
                            }
                            if let secondary = item.secondaryTag {
                                archivePill(secondary.0, color: secondary.1, scale: scale)
                            }
                        }
                        .padding(.top, 8 * scale)

                        if item.isFavorite {
                            Image(systemName: "star.fill")
                                .font(.system(size: 18 * scale, weight: .medium))
                                .foregroundStyle(Color(hex: "FFD700"))
                        }
                    }
                }
                .padding(.horizontal, 16 * scale)
            )
    }

    private func swipeableArchiveCard(item: ArchiveItemViewData, scale: CGFloat) -> some View {
        SwipeableArchiveCardRow(
            item: item,
            scale: scale,
            isOpen: Binding(
                get: { openCardID == item.id },
                set: { openCardID = $0 ? item.id : nil }
            ),
            onFavoriteTap: {
                appViewModel.toggleFavorite(for: item.id)
                openCardID = nil
            },
            onEditTap: {
                appViewModel.openLinkedPath(from: item)
                openCardID = nil
            },
            onDeleteTap: {
                appViewModel.deleteArchiveItem(item.id)
                openCardID = nil
            },
            content: { archiveCard(item: item, scale: scale) }
        )
    }

    private func archivePill(_ text: String, color: String, scale: CGFloat) -> some View {
        Text(text)
            .font(.system(size: 8 * scale))
            .foregroundStyle(.white)
            .padding(.horizontal, 4 * scale)
            .frame(height: 14 * scale)
            .background(
                RoundedRectangle(cornerRadius: 5 * scale, style: .continuous)
                    .fill(Color(hex: color))
            )
    }

    private func emptyState(scale: CGFloat, segment: ArchiveSegment) -> some View {
        VStack(spacing: 12 * scale) {
            Image("Group")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 115 * scale, height: 146 * scale)

            Text(emptyArchiveTitle(segment))
                .font(.system(size: 20 * scale, weight: .semibold))
                .foregroundStyle(Color(hex: "2D2449"))
                .multilineTextAlignment(.center)

            if segment == .sessions {
                Text("Sessions appear after you finish a path.")
                    .font(.system(size: 13 * scale, weight: .regular))
                    .foregroundStyle(Color(hex: "6B6B80"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8 * scale)
            }

            Button {
                emptyArchivePrimaryAction(segment)
            } label: {
                Text(emptyArchiveButtonTitle(segment))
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
        }
        .frame(width: 294 * scale)
    }

    private func emptyArchiveTitle(_ segment: ArchiveSegment) -> String {
        switch segment {
        case .notes: return "No notes yet"
        case .sessions: return "No sessions yet"
        case .all: return "No data available"
        }
    }

    private func emptyArchiveButtonTitle(_ segment: ArchiveSegment) -> String {
        switch segment {
        case .notes: return "New quick note"
        case .sessions: return "Browse paths"
        case .all: return "Create a first path"
        }
    }

    private func emptyArchivePrimaryAction(_ segment: ArchiveSegment) {
        switch segment {
        case .notes:
            appViewModel.openQuickNote(context: .none)
        case .sessions:
            appViewModel.selectedTab = .paths
        case .all:
            appViewModel.openCreatePath()
        }
    }
}

private struct SwipeableArchiveCardRow<Content: View>: View {
    let item: ArchiveItemViewData
    let scale: CGFloat
    @Binding var isOpen: Bool
    let onFavoriteTap: () -> Void
    let onEditTap: () -> Void
    let onDeleteTap: () -> Void
    @ViewBuilder let content: () -> Content

    @State private var dragOffset: CGFloat = 0

    var body: some View {
        let actionWidth = 30 * scale
        let actionGap = 8 * scale
        let actionTrailingInset = 16 * scale
        let buttonsWidth = (actionWidth * 3) + (actionGap * 2)
        let revealWidth = max(buttonsWidth + actionTrailingInset, 1)
        let currentOffset = isOpen ? -revealWidth : dragOffset

        ZStack(alignment: .trailing) {
            HStack(spacing: actionGap) {
                Button(action: onFavoriteTap) {
                    archiveActionButton(
                        background: item.isFavorite ? Color(hex: "10B981") : Color(hex: "2D2449"),
                        icon: "star.fill",
                        iconColor: item.isFavorite ? Color(hex: "1A1A2E") : .white,
                        scale: scale
                    )
                }
                .buttonStyle(NestPlainButtonStyle())

                Button(action: onEditTap) {
                    archiveActionButton(
                        background: Color(hex: "FFD700"),
                        icon: "square.and.pencil",
                        iconColor: Color(hex: "2D2449"),
                        scale: scale
                    )
                }
                .buttonStyle(NestPlainButtonStyle())

                Button(action: onDeleteTap) {
                    archiveActionButton(
                        background: Color(hex: "FF1466"),
                        icon: "trash",
                        iconColor: .white,
                        scale: scale
                    )
                }
                .buttonStyle(NestPlainButtonStyle())
            }
            .frame(width: revealWidth, alignment: .trailing)

            content()
                .offset(x: currentOffset)
                .gesture(
                    DragGesture(minimumDistance: 8)
                        .onChanged { value in
                            let base = isOpen ? -revealWidth : 0
                            let proposed = base + value.translation.width
                            dragOffset = min(0, max(-revealWidth, proposed))
                        }
                        .onEnded { value in
                            let base = isOpen ? -revealWidth : 0
                            let final = base + value.translation.width
                            let shouldOpen = final < -(revealWidth * 0.45)

                            withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                                isOpen = shouldOpen
                                dragOffset = 0
                            }
                        }
                )
        }
        .frame(height: 80 * scale)
        .clipped()
        .onChange(of: isOpen) { open in
            if !open {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                    dragOffset = 0
                }
            }
        }
    }

    private func archiveActionButton(background: Color, icon: String, iconColor: Color, scale: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 6 * scale, style: .continuous)
            .fill(background)
            .frame(width: 30 * scale, height: 30 * scale)
            .overlay(
                Image(systemName: icon)
                    .font(.system(size: 16 * scale, weight: .medium))
                    .foregroundStyle(iconColor)
            )
    }
}
