import SwiftUI

struct TodayDashboardView: View {
    @EnvironmentObject private var appViewModel: AppViewModel

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width / 390, proxy.size.height / 844)
            let topBackgroundHeight = proxy.safeAreaInsets.top + (144 * scale)

            ZStack(alignment: .topTrailing) {
                Color.white.ignoresSafeArea()

                Color(hex: "2D2449")
                    .frame(height: topBackgroundHeight)
                    .frame(maxWidth: .infinity, alignment: .top)
                    .ignoresSafeArea(edges: .top)

                VStack(spacing: 0) {
                    header(scale: scale)

                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 16 * scale) {
                        if let path = appViewModel.nextPathHero {
                            nextPathCard(path, scale: scale)
                        }

                        if !appViewModel.todayRituals.isEmpty {
                            TodayRitualsSectionView(scale: scale)
                                .padding(.top, 28 * scale)
                        }

                        if !appViewModel.todayWalks.isEmpty {
                            TodayWalksSectionView(scale: scale)
                                .padding(.top, 28 * scale)
                        }

                        if !appViewModel.todayHabits.isEmpty {
                            habitsSection(scale: scale)
                                .padding(.top, 28 * scale)
                        }

                        if !appViewModel.recentNotes.isEmpty {
                            notesSection(scale: scale)
                        }
                    }
                        .padding(.horizontal, 24 * scale)
                        .padding(.bottom, 120 * scale)
                    }
                }

                Button {
                    appViewModel.openQuickNote(context: .none)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 20 * scale, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 70 * scale, height: 70 * scale)
                        .background(Circle().fill(Color(hex: "FF1466")))
                        .shadow(color: Color(hex: "FF1466").opacity(0.75), radius: 3 * scale)
                }
                .buttonStyle(NestPlainButtonStyle())
                .padding(.trailing, 24 * scale)
                .padding(.bottom, 107 * scale)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            }
        }
    }

    private func header(scale: CGFloat) -> some View {
        HStack(spacing: 8 * scale) {
            Image("🐔")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 50 * scale, height: 50 * scale)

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
        .padding(.top, 12 * scale)
        .padding(.leading, 18 * scale)
        .frame(maxWidth: .infinity, minHeight: 120 * scale, alignment: .leading)
    }

    private func nextPathCard(_ path: PathModel, scale: CGFloat) -> some View {
        let isCompletedToday = appViewModel.isPathCompletedToday(path.id)

        return RoundedRectangle(cornerRadius: 24 * scale, style: .continuous)
            .fill(.white)
            .shadow(color: Color(hex: "2D2449").opacity(0.5), radius: 4 * scale)
            .frame(height: 153 * scale)
            .overlay(
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top, spacing: 8 * scale) {
                        RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
                            .fill(Color(hex: "2D2449"))
                            .frame(width: 48 * scale, height: 48 * scale)
                            .overlay(
                                Image(path.type.assetName)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 32 * scale, height: 32 * scale)
                            )

                        VStack(alignment: .leading, spacing: 2 * scale) {
                            Text("NEXT PATH")
                                .font(.system(size: 12 * scale, weight: .regular))
                                .foregroundStyle(Color(hex: "6B6B80"))

                            Text(path.title.uppercased())
                                .font(.system(size: 14 * scale, weight: .semibold))
                                .foregroundStyle(Color(hex: "2D2449"))

                            Text(appViewModel.nextPathCardSubtitle(for: path))
                                .font(.system(size: 10 * scale, weight: .regular))
                                .foregroundStyle(Color(hex: "6B6B80"))
                                .lineLimit(2)
                                .minimumScaleFactor(0.85)
                        }

                        Spacer(minLength: 0)

                        Text(appViewModel.nextPathProgressLabel(for: path))
                            .font(.system(size: 15 * scale, weight: .semibold))
                            .foregroundStyle(Color(hex: "FF1466"))
                    }

                    Spacer(minLength: 21 * scale)

                    Button {
                        appViewModel.startSession(for: path)
                    } label: {
                        Text(isCompletedToday ? "Done" : "Start Journey")
                            .font(.system(size: 16 * scale, weight: .semibold))
                            .foregroundStyle(isCompletedToday ? .white : Color(hex: "2D2449"))
                            .frame(width: 310 * scale, height: 52 * scale)
                            .background(
                                RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
                                    .fill(isCompletedToday ? Color(hex: "FF1466") : Color(hex: "FFD700"))
                                    .shadow(
                                        color: isCompletedToday ? Color(hex: "FF1466").opacity(0.65) : Color(hex: "FFCF2A"),
                                        radius: 7.8 * scale
                                    )
                            )
                    }
                    .buttonStyle(NestPlainButtonStyle())
                }
                .padding(.horizontal, 16 * scale)
                .padding(.top, 16 * scale)
                .padding(.bottom, 16 * scale)
            )
    }

    private func habitsSection(scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 12 * scale) {
            HStack(spacing: 7 * scale) {
                Image("🪺")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20 * scale, height: 20 * scale)

                Text("Habits Today")
                    .font(.system(size: 20 * scale, weight: .semibold))
                    .foregroundStyle(Color(hex: "2D2449"))
            }

            ForEach(appViewModel.todayHabits) { habit in
                let isDone = appViewModel.isPathCompletedToday(habit.id)

                RoundedRectangle(cornerRadius: 16 * scale, style: .continuous)
                    .fill(.white)
                    .shadow(color: Color(hex: "2D2449").opacity(0.15), radius: 4 * scale)
                    .frame(height: 56 * scale)
                    .overlay(
                        HStack {
                            Circle()
                                .fill(isDone ? Color(hex: "10B981") : Color(hex: "F0F0F4"))
                                .frame(width: 28 * scale, height: 28 * scale)
                                .overlay(
                                    Group {
                                        if isDone {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 12 * scale, weight: .bold))
                                                .foregroundStyle(.white)
                                        }
                                    }
                                )

                            Text(habit.title)
                                .font(.system(size: 15 * scale, weight: .semibold))
                                .foregroundStyle(Color(hex: "2D2449"))

                            Spacer()

                            if isDone {
                                Image("🪺")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 20 * scale, height: 28 * scale)
                                    .opacity(0.45)
                            }
                        }
                        .padding(.horizontal, 16 * scale)
                    )
                    .onTapGesture {
                        NestButtonSound.playTap()
                        appViewModel.completeHabitToday(habit.id)
                    }
            }

            VStack(alignment: .leading, spacing: 12 * scale) {
                HStack {
                    Text("Daily Progress")
                        .font(.system(size: 15 * scale, weight: .semibold))
                        .foregroundStyle(Color(hex: "2D2449"))

                    Spacer()

                    Text(appViewModel.dailyHabitProgressText)
                        .font(.system(size: 15 * scale, weight: .semibold))
                        .foregroundStyle(Color(hex: "FF1466"))
                }

                ZStack(alignment: .leading) {
                    let isComplete = appViewModel.dailyHabitCompletedCount == appViewModel.todayHabits.count && !appViewModel.todayHabits.isEmpty

                    Capsule(style: .continuous)
                        .fill(Color(hex: "F0F0F4"))
                        .frame(height: 8 * scale)

                    GeometryReader { proxy in
                        let barW = max(0, proxy.size.width)
                        let denom = CGFloat(max(appViewModel.todayHabits.count, 1))
                        let fillW = barW * CGFloat(appViewModel.dailyHabitCompletedCount) / denom
                        let safeFill = fillW.isFinite ? fillW : 0
                        Capsule(style: .continuous)
                            .fill(isComplete ? Color(hex: "FF1466") : Color(hex: "FFD700"))
                            .frame(
                                width: max(8 * scale, safeFill),
                                height: 8 * scale
                            )
                    }
                }
                .frame(height: 12 * scale)
            }
        }
    }

    private func notesSection(scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 12 * scale) {
            HStack {
                HStack(spacing: 7 * scale) {
                    Image("two__ton")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20 * scale, height: 20 * scale)

                    Text("Recent Ideas")
                        .font(.system(size: 20 * scale, weight: .semibold))
                        .foregroundStyle(Color(hex: "2D2449"))
                }

                Spacer()

                Button("All Notes") {
                    appViewModel.selectedTab = .archive
                }
                .font(.system(size: 13 * scale, weight: .regular))
                .foregroundStyle(Color(hex: "FF1466"))
                .buttonStyle(NestPlainButtonStyle())
            }

            ForEach(appViewModel.recentNotes) { note in
                RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
                    .fill(.white)
                    .shadow(color: Color(hex: "2D2449").opacity(0.15), radius: 4 * scale)
                    .overlay(
                        VStack(alignment: .leading, spacing: 6 * scale) {
                            Text(noteTitle(for: note))
                            .font(.system(size: 15 * scale, weight: .semibold))
                            .foregroundStyle(Color(hex: "2D2449"))

                            Text(noteTagsLine(for: note))
                                .font(.system(size: 12 * scale))
                                .foregroundStyle(Color(hex: "6B6B80"))
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16 * scale)
                    )
                    .frame(height: 60 * scale)
            }
        }
    }

    private func noteTitle(for note: QuickNoteModel) -> String {
        let trimmed = note.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "Quick Note" }
        return String(trimmed.prefix(28))
    }

    private func noteTagsLine(for note: QuickNoteModel) -> String {
        guard !note.tags.isEmpty else { return "No tags" }
        return note.tags.prefix(5).map { "#\($0)" }.joined(separator: " ")
    }
}


private struct TodayRitualsSectionView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    let scale: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 12 * scale) {
            HStack(spacing: 7 * scale) {
                Image("Frame")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20 * scale, height: 20 * scale)

                Text("Rituals Today")
                    .font(.system(size: 20 * scale, weight: .semibold))
                    .foregroundStyle(Color(hex: "2D2449"))
            }

            ForEach(appViewModel.todayRituals) { ritual in
                TodayRitualRowView(ritual: ritual, scale: scale)
            }
        }
    }
}

private struct TodayWalksSectionView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    let scale: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 12 * scale) {
            HStack(spacing: 7 * scale) {
                Image(PathType.walk.assetName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20 * scale, height: 20 * scale)

                Text("Walks Today")
                    .font(.system(size: 20 * scale, weight: .semibold))
                    .foregroundStyle(Color(hex: "2D2449"))
            }

            ForEach(appViewModel.todayWalks) { walk in
                TodayWalkRowView(walk: walk, scale: scale)
            }
        }
    }
}

private struct TodayWalkRowView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    let walk: PathModel
    let scale: CGFloat

    private var doneToday: Bool {
        appViewModel.isPathCompletedToday(walk.id)
    }

    var body: some View {
        RoundedRectangle(cornerRadius: 16 * scale, style: .continuous)
            .fill(.white)
            .shadow(color: Color(hex: "2D2449").opacity(0.15), radius: 4 * scale)
            .frame(height: 56 * scale)
            .overlay(
                HStack(spacing: 12 * scale) {
                    RoundedRectangle(cornerRadius: 10 * scale, style: .continuous)
                        .fill(Color(hex: "2D2449").opacity(0.12))
                        .frame(width: 36 * scale, height: 36 * scale)
                        .overlay(
                            Image(walk.type.assetName)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 22 * scale, height: 22 * scale)
                        )

                    VStack(alignment: .leading, spacing: 2 * scale) {
                        Text(walk.title)
                            .font(.system(size: 15 * scale, weight: .semibold))
                            .foregroundStyle(Color(hex: "2D2449"))
                            .lineLimit(1)

                        Text("\(walk.steps.count) steps • \(walk.scheduleSummary())")
                            .font(.system(size: 11 * scale, weight: .regular))
                            .foregroundStyle(Color(hex: "6B6B80"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }

                    Spacer(minLength: 0)

                    if doneToday {
                        Circle()
                            .fill(Color(hex: "10B981"))
                            .frame(width: 28 * scale, height: 28 * scale)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12 * scale, weight: .bold))
                                    .foregroundStyle(.white)
                            )
                    } else {
                        Text("Start")
                            .font(.system(size: 13 * scale, weight: .semibold))
                            .foregroundStyle(Color(hex: "FF1466"))
                    }
                }
                .padding(.horizontal, 14 * scale)
            )
            .onTapGesture {
                NestButtonSound.playTap()
                appViewModel.startSession(for: walk)
            }
    }
}

private struct TodayRitualRowView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    let ritual: PathModel
    let scale: CGFloat

    private var doneToday: Bool {
        appViewModel.isPathCompletedToday(ritual.id)
    }

    var body: some View {
        RoundedRectangle(cornerRadius: 16 * scale, style: .continuous)
            .fill(.white)
            .shadow(color: Color(hex: "2D2449").opacity(0.15), radius: 4 * scale)
            .frame(height: 56 * scale)
            .overlay(
                HStack(spacing: 12 * scale) {
                    RoundedRectangle(cornerRadius: 10 * scale, style: .continuous)
                        .fill(Color(hex: "2D2449").opacity(0.12))
                        .frame(width: 36 * scale, height: 36 * scale)
                        .overlay(
                            Image("Frame 1")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 22 * scale, height: 22 * scale)
                        )

                    VStack(alignment: .leading, spacing: 2 * scale) {
                        Text(ritual.title)
                            .font(.system(size: 15 * scale, weight: .semibold))
                            .foregroundStyle(Color(hex: "2D2449"))
                            .lineLimit(1)

                        Text("\(ritual.steps.count) steps • \(ritual.scheduleSummary())")
                            .font(.system(size: 11 * scale, weight: .regular))
                            .foregroundStyle(Color(hex: "6B6B80"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }

                    Spacer(minLength: 0)

                    if doneToday {
                        Circle()
                            .fill(Color(hex: "10B981"))
                            .frame(width: 28 * scale, height: 28 * scale)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12 * scale, weight: .bold))
                                    .foregroundStyle(.white)
                            )
                    } else {
                        Text("Start")
                            .font(.system(size: 13 * scale, weight: .semibold))
                            .foregroundStyle(Color(hex: "FF1466"))
                    }
                }
                .padding(.horizontal, 14 * scale)
            )
            .onTapGesture {
                NestButtonSound.playTap()
                appViewModel.startSession(for: ritual)
            }
    }
}

#Preview {
    TodayDashboardView()
        .environmentObject(AppViewModel())
}
