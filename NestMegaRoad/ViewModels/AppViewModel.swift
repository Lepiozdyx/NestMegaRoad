import Foundation
import SwiftUI

@MainActor
final class AppViewModel: ObservableObject {
    @Published var didCompleteOnboarding: Bool
    @Published var selectedTab: AppTab = .today
    @Published var paths: [PathModel]
    @Published var sessions: [SessionModel]
    @Published var notes: [QuickNoteModel]

    @Published var showingPathEditor = false
    @Published var showingQuickNote = false
 
    @Published private(set) var swipePanelDismissGeneration = 0
    @Published var todayJourneySessionID: UUID?
    @Published var pathDraft: PathDraft
    @Published var quickNoteDraft: QuickNoteDraft

    private let storage: UserDefaultsStorage

    init(storage: UserDefaultsStorage = UserDefaultsStorage()) {
        self.storage = storage

        if let snapshot = storage.loadSnapshot(), !Self.isLegacyDemoSnapshot(snapshot) {
            didCompleteOnboarding = snapshot.didCompleteOnboarding
            paths = snapshot.paths
            sessions = snapshot.sessions
            notes = snapshot.notes
        } else {
            didCompleteOnboarding = false
            paths = []
            sessions = []
            notes = []
        }

        pathDraft = .empty
        quickNoteDraft = .empty
        todayJourneySessionID = nil
    }

    var pinnedPath: PathModel? {
        paths.first(where: \.isPinned)
    }


    var nextPathHero: PathModel? {
        if let queue = todayQueueHeroPathByCreatedAt() {
            return queue
        }
        let cal = Calendar.current
        let todayCompleted = sessions.filter {
            $0.status == .completed && cal.isDateInToday($0.finishedAt ?? $0.startedAt)
        }
        guard let session = todayCompleted.max(by: { a, b in
            (a.finishedAt ?? a.startedAt) < (b.finishedAt ?? b.startedAt)
        }) else { return nil }
        return paths.first(where: { $0.id == session.pathID })
    }

  
    private func todayQueueHeroPathByCreatedAt() -> PathModel? {
        paths
            .filter { path in
                guard path.appearsInTodayLists() else { return false }
                if sessions.contains(where: { $0.pathID == path.id && $0.status == .inProgress }) {
                    return true
                }
                return !isPathCompletedToday(path.id)
            }
            .min(by: pathCompareEarlierInQueue)
    }


    private func pathCompareEarlierInQueue(_ a: PathModel, _ b: PathModel) -> Bool {
        if a.createdAt != b.createdAt {
            return a.createdAt < b.createdAt
        }
        let ia = paths.firstIndex(where: { $0.id == a.id }) ?? 0
        let ib = paths.firstIndex(where: { $0.id == b.id }) ?? 0
        return ia > ib
    }


    var activeSession: SessionModel? {
        let inProgress = sessions.filter { $0.status == .inProgress }
        guard !inProgress.isEmpty else { return nil }
        return inProgress.min { a, b in
            let ca = paths.first(where: { $0.id == a.pathID })?.createdAt ?? .distantFuture
            let cb = paths.first(where: { $0.id == b.pathID })?.createdAt ?? .distantFuture
            if ca != cb { return ca < cb }
            return a.startedAt < b.startedAt
        }
    }

    func dismissSwipePanels() {
        swipePanelDismissGeneration += 1
    }

    var completedSession: SessionModel? {
        sessions.last(where: { $0.status == .completed })
    }

    func completedSession(for pathID: UUID) -> SessionModel? {
        sessions.last(where: { $0.pathID == pathID && $0.status == .completed })
    }

    var lastSession: SessionModel? {
        sessions.sorted(by: { $0.startedAt > $1.startedAt }).first
    }

    var todayHabits: [PathModel] {
        paths
            .filter { p in
                p.type == .habit && p.appearsInTodayLists()
            }
            .sorted(by: { $0.createdAt < $1.createdAt })
    }

    var todayRituals: [PathModel] {
        paths
            .filter { p in
                p.type == .ritual && p.appearsInTodayLists()
            }
            .sorted(by: { $0.createdAt < $1.createdAt })
    }

    var todayWalks: [PathModel] {
        paths
            .filter { p in
                p.type == .walk && p.appearsInTodayLists()
            }
            .sorted(by: { $0.createdAt < $1.createdAt })
    }

    var recentNotes: [QuickNoteModel] {
        notes.sorted(by: { $0.createdAt > $1.createdAt }).prefix(15).map { $0 }
    }

    var shouldShowTodayEmpty: Bool {
        activeSession == nil &&
        nextPathHero == nil &&
        todayRituals.isEmpty &&
        todayWalks.isEmpty &&
        todayHabits.isEmpty &&
        recentNotes.isEmpty
    }

    func nextPathProgressLabel(for path: PathModel) -> String {
        "\(currentProgressCount(for: path))/\(path.steps.count)"
    }

   
    func nextPathCardSubtitle(for path: PathModel) -> String {
        let tail = "\(path.steps.count) steps · \(path.scheduleSummary())"
        if let active = activeSession, active.pathID == path.id, active.status == .inProgress {
            let done = Set(active.completedStepIDs)
            if let title = path.steps.first(where: { !done.contains($0.id) })?.title {
                return "Next: \(title) · \(tail)"
            }
            return tail
        }
        if isPathCompletedToday(path.id) {
            if let last = lastCompletedStepTitleToday(for: path) {
                return "Last: \(last) · \(tail)"
            }
            return "Finished today · \(tail)"
        }
        if let next = firstIncompleteStepTitle(for: path) {
            return "Next: \(next) · \(tail)"
        }
        return tail
    }

    private func firstIncompleteStepTitle(for path: PathModel) -> String? {
        if let active = activeSession, active.pathID == path.id, active.status == .inProgress {
            let done = Set(active.completedStepIDs)
            return path.steps.first(where: { !done.contains($0.id) })?.title
        }
        if isPathCompletedToday(path.id) { return nil }
        return path.steps.first?.title
    }

    private func lastCompletedStepTitleToday(for path: PathModel) -> String? {
        guard isPathCompletedToday(path.id) else { return nil }
        let cal = Calendar.current
        guard let session = sessions
            .filter({
                $0.pathID == path.id &&
                    $0.status == .completed &&
                    cal.isDateInToday($0.finishedAt ?? $0.startedAt)
            })
            .max(by: { a, b in (a.finishedAt ?? a.startedAt) < (b.finishedAt ?? b.startedAt) }) else {
            return path.steps.last?.title
        }
        guard let lastId = session.completedStepIDs.last,
              let step = path.steps.first(where: { $0.id == lastId }) else {
            return path.steps.last?.title
        }
        return step.title
    }

    var dailyHabitCompletedCount: Int {
        todayHabits.filter { habit in
            isPathCompletedToday(habit.id)
        }.count
    }

    var dailyHabitProgressText: String {
        "\(dailyHabitCompletedCount)/\(max(todayHabits.count, 1))"
    }

    func currentProgressCount(for path: PathModel) -> Int {
        if let active = activeSession, active.pathID == path.id {
            return active.completedStepIDs.count
        }

        if let completed = completedSession(for: path.id),
           Calendar.current.isDateInToday(completed.finishedAt ?? completed.startedAt) {
            return completed.completedStepIDs.count
        }

        return 0
    }

    func isPathCompletedToday(_ pathID: UUID) -> Bool {
        guard let completed = completedSession(for: pathID) else { return false }
        return Calendar.current.isDateInToday(completed.finishedAt ?? completed.startedAt)
    }

    func completeOnboarding() {
        didCompleteOnboarding = true
        persist()
    }

    func openCreatePath() {
        pathDraft = .empty
        showingPathEditor = true
    }

    func openEditPath(_ path: PathModel) {
        pathDraft = PathDraft(path: path)
        showingPathEditor = true
    }

    func closePathEditor() {
        showingPathEditor = false
        DispatchQueue.main.async {
            if !self.showingPathEditor {
                self.pathDraft = .empty
            }
        }
    }

    func savePathDraft() {
        let sanitizedTitle = pathDraft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let sanitizedSteps = pathDraft.steps
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .prefix(7)
            .map { PathStep(title: $0) }

        guard !sanitizedTitle.isEmpty, !sanitizedSteps.isEmpty else {
            return
        }

        if pathDraft.frequency == .scheduled {
            let days = Self.normalizedWeekdayList(pathDraft.scheduledWeekdays)
            guard !days.isEmpty else { return }
        }

        let calendar = Calendar.current
        let (weeklyDay, schedDays) = Self.resolvedScheduleFields(
            frequency: pathDraft.frequency,
            weeklyWeekday: pathDraft.weeklyWeekday,
            scheduledWeekdays: pathDraft.scheduledWeekdays,
            createdAtFallback: pathDraft.editingPathID.flatMap { id in paths.first(where: { $0.id == id })?.createdAt } ?? .now,
            calendar: calendar
        )

        if pathDraft.showOnToday {
            for index in paths.indices {
                paths[index].isPinned = false
            }
        }

        if let editingID = pathDraft.editingPathID,
           let existingIndex = paths.firstIndex(where: { $0.id == editingID }) {
            paths[existingIndex].title = sanitizedTitle
            paths[existingIndex].type = pathDraft.type
            paths[existingIndex].description = pathDraft.description.trimmingCharacters(in: .whitespacesAndNewlines)
            paths[existingIndex].steps = sanitizedSteps
            paths[existingIndex].frequency = pathDraft.frequency
            paths[existingIndex].isPinned = pathDraft.showOnToday
            paths[existingIndex].weeklyWeekday = weeklyDay
            paths[existingIndex].scheduledWeekdays = schedDays
            paths[existingIndex].updatedAt = .now
        } else {
            let newPath = PathModel(
                title: sanitizedTitle,
                type: pathDraft.type,
                description: pathDraft.description.trimmingCharacters(in: .whitespacesAndNewlines),
                steps: sanitizedSteps,
                frequency: pathDraft.frequency,
                isPinned: pathDraft.showOnToday,
                weeklyWeekday: weeklyDay,
                scheduledWeekdays: schedDays
            )
            paths.insert(newPath, at: 0)
        }

        selectedTab = pathDraft.showOnToday ? .today : .paths
        showingPathEditor = false
        DispatchQueue.main.async {
            if !self.showingPathEditor {
                self.pathDraft = .empty
            }
        }
        persist()
    }

    func deletePath(_ pathID: UUID) {
        let deletedSessionIDs = Set(sessions.filter { $0.pathID == pathID }.map(\.id))
        paths.removeAll { $0.id == pathID }
        sessions.removeAll { $0.pathID == pathID }
        if let todayJourneySessionID, deletedSessionIDs.contains(todayJourneySessionID) {
            self.todayJourneySessionID = nil
        }
        notes.indices.forEach { index in
            if notes[index].linkedPathID == pathID {
                notes[index].linkedPathID = nil
                notes[index].linkedSessionID = nil
                notes[index].context = .none
            }
        }
        persist()
    }

    func startPinnedPath() {
        guard let path = pinnedPath else { return }
        startSession(for: path)
    }

    func startSession(for path: PathModel) {
        selectedTab = .today

        if let active = activeSession, active.pathID == path.id {
            todayJourneySessionID = active.id
            return
        }

        if let completed = completedSession(for: path.id) {
            todayJourneySessionID = completed.id
            return
        }

        let session = SessionModel(pathID: path.id, status: .inProgress, completedStepIDs: [])
        sessions.append(session)
        todayJourneySessionID = session.id
        persist()
    }

    func openLinkedPath(from archiveItem: ArchiveItemViewData) {
        switch archiveItem.type {
        case .note:
            if let note = notes.first(where: { $0.id == archiveItem.id }) {
                openEditQuickNote(note)
            }
        case .session:
            if let session = sessions.first(where: { $0.id == archiveItem.id }),
               let path = paths.first(where: { $0.id == session.pathID }) {
                openEditPath(path)
            }
        }
    }

    func toggleStep(_ stepID: UUID, in sessionID: UUID) {
        guard let index = sessions.firstIndex(where: { $0.id == sessionID }) else { return }

        if let existing = sessions[index].completedStepIDs.firstIndex(of: stepID) {
            sessions[index].completedStepIDs.remove(at: existing)
        } else {
            sessions[index].completedStepIDs.append(stepID)
        }

        persist()
    }

    func finishSession(_ sessionID: UUID) {
        guard let index = sessions.firstIndex(where: { $0.id == sessionID }) else { return }
        sessions[index].status = .completed
        sessions[index].finishedAt = .now
        todayJourneySessionID = sessionID
        persist()
    }

    func completeHabitToday(_ pathID: UUID) {
        guard let path = paths.first(where: { $0.id == pathID }) else { return }
        guard !isPathCompletedToday(pathID) else { return }

        if let activeIndex = sessions.firstIndex(where: { $0.pathID == pathID && $0.status == .inProgress }) {
            sessions[activeIndex].completedStepIDs = path.steps.map(\.id)
            sessions[activeIndex].status = .completed
            sessions[activeIndex].finishedAt = .now
        } else {
            let completedSession = SessionModel(
                pathID: pathID,
                startedAt: .now,
                finishedAt: .now,
                status: .completed,
                completedStepIDs: path.steps.map(\.id)
            )
            sessions.append(completedSession)
        }

        if let currentJourneyID = todayJourneySessionID,
           sessions.first(where: { $0.id == currentJourneyID })?.pathID == pathID {
            todayJourneySessionID = nil
        }

        persist()
    }

    func closeTodayJourney() {
        todayJourneySessionID = nil
    }

    func openQuickNote(context: QuickNotePathOption) {
        quickNoteDraft = QuickNoteDraft.empty
        quickNoteDraft.context = context
        showingQuickNote = true
    }

    func openEditQuickNote(_ note: QuickNoteModel) {
        quickNoteDraft = QuickNoteDraft(
            editingNoteID: note.id,
            text: note.text,
            tags: note.tags.joined(separator: ", "),
            context: note.context
        )
        showingQuickNote = true
    }

    func closeQuickNote() {
        showingQuickNote = false
        DispatchQueue.main.async {
            if !self.showingQuickNote {
                self.quickNoteDraft = .empty
            }
        }
    }

    func saveQuickNote() {
        let trimmedText = quickNoteDraft.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return }

        let parsedTags = quickNoteDraft.tags
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .prefix(5)
            .map { String($0.prefix(20)) }

        let linkedPathID: UUID?
        let linkedSessionID: UUID?

        switch quickNoteDraft.context {
        case .none:
            linkedPathID = nil
            linkedSessionID = nil
        case .current:
            linkedPathID = activeSession.flatMap { session in
                paths.first(where: { $0.id == session.pathID })?.id
            }
            linkedSessionID = activeSession?.id
        case .last:
            linkedPathID = lastSession?.pathID
            linkedSessionID = lastSession?.id
        }

        if let editingNoteID = quickNoteDraft.editingNoteID,
           let noteIndex = notes.firstIndex(where: { $0.id == editingNoteID }) {
            notes[noteIndex].text = String(trimmedText.prefix(240))
            notes[noteIndex].tags = parsedTags
            notes[noteIndex].context = quickNoteDraft.context
            notes[noteIndex].linkedPathID = linkedPathID
            notes[noteIndex].linkedSessionID = linkedSessionID
        } else {
            let note = QuickNoteModel(
                text: String(trimmedText.prefix(240)),
                tags: parsedTags,
                context: quickNoteDraft.context,
                linkedPathID: linkedPathID,
                linkedSessionID: linkedSessionID,
                isFavorite: false
            )

            notes.insert(note, at: 0)
        }
        showingQuickNote = false
        DispatchQueue.main.async {
            if !self.showingQuickNote {
                self.quickNoteDraft = .empty
            }
        }
        persist()
    }

    func toggleFavorite(for archiveID: UUID) {
        if let noteIndex = notes.firstIndex(where: { $0.id == archiveID }) {
            notes[noteIndex].isFavorite.toggle()
            persist()
            return
        }

        if let sessionIndex = sessions.firstIndex(where: { $0.id == archiveID }) {
            sessions[sessionIndex].isFavorite.toggle()
            persist()
        }
    }

    func deleteArchiveItem(_ archiveID: UUID) {
        if notes.contains(where: { $0.id == archiveID }) {
            notes.removeAll { $0.id == archiveID }
            persist()
            return
        }

        if sessions.contains(where: { $0.id == archiveID }) {
            sessions.removeAll { $0.id == archiveID }
            persist()
        }
    }

    func archiveItems(segment: ArchiveSegment, favoritesOnly: Bool) -> [ArchiveItemViewData] {
        var items: [ArchiveItemViewData] = []

        if segment == .all || segment == .sessions {
            items += sessions.compactMap { session in
                guard let path = paths.first(where: { $0.id == session.pathID }) else { return nil }

                let statusTag: (String, String) = session.status == .completed
                    ? ("Completed", "10B981")
                    : ("In Progress", "FFD700")
                let completedSteps = session.completedStepIDs.count
                let sessionPreview: String
                if session.status == .completed {
                    sessionPreview = "\(completedSteps)/\(path.steps.count) steps completed"
                } else {
                    sessionPreview = "\(completedSteps)/\(path.steps.count) steps completed"
                }

                return ArchiveItemViewData(
                    id: session.id,
                    icon: path.type.assetName,
                    title: path.title,
                    category: path.type.rawValue,
                    description: sessionPreview,
                    noteTags: [],
                    isFavorite: session.isFavorite,
                    primaryTag: statusTag,
                    secondaryTag: ("Session", "FF1466"),
                    type: .session,
                    date: session.finishedAt ?? session.startedAt
                )
            }
        }

        if segment == .all || segment == .notes {
            items += notes.map { note in
                let title = note.linkedPathID.flatMap { id in
                    paths.first(where: { $0.id == id })?.title
                } ?? "Quick Note"

                return ArchiveItemViewData(
                    id: note.id,
                    icon: "two__ton",
                    title: title,
                    category: nil,
                    description: nil,
                    noteTags: note.tags.map { "#\($0)" },
                    isFavorite: note.isFavorite,
                    primaryTag: ("Note", "FF1466"),
                    secondaryTag: nil,
                    type: .note,
                    date: note.createdAt
                )
            }
        }

        let filtered = items
            .filter { !favoritesOnly || $0.isFavorite }
            .sorted(by: { $0.date > $1.date })

        return filtered
    }

    private func persist() {
        storage.saveSnapshot(
            AppStateSnapshot(
                didCompleteOnboarding: didCompleteOnboarding,
                paths: paths,
                sessions: sessions,
                notes: notes
            )
        )
    }

    private static func normalizedWeekdayList(_ values: [Int]) -> [Int] {
        Array(Set(values.filter { (1...7).contains($0) })).sorted()
    }

    private static func resolvedScheduleFields(
        frequency: Frequency,
        weeklyWeekday: Int?,
        scheduledWeekdays: [Int],
        createdAtFallback: Date,
        calendar: Calendar
    ) -> (weeklyDay: Int?, sched: [Int]) {
        switch frequency {
        case .daily:
            return (nil, [])
        case .weekly:
            let day = weeklyWeekday ?? calendar.component(.weekday, from: createdAtFallback)
            let clamped = (1...7).contains(day) ? day : calendar.component(.weekday, from: .now)
            return (clamped, [])
        case .scheduled:
            return (nil, normalizedWeekdayList(scheduledWeekdays))
        }
    }

    private static func isLegacyDemoSnapshot(_ snapshot: AppStateSnapshot) -> Bool {
        let hasDemoPath = snapshot.paths.contains {
            $0.title == "Morning Walk" || $0.title == "Drink 2L Water"
        }
        let hasDemoNote = snapshot.notes.contains {
            $0.text == "Idea for the project: add dark mode."
        }

        return hasDemoPath || hasDemoNote
    }

}

struct PathDraft {
    var editingPathID: UUID?
    var title: String
    var type: PathType
    var description: String
    var steps: [String]
    var frequency: Frequency
    var showOnToday: Bool
    var weeklyWeekday: Int?
    var scheduledWeekdays: [Int]

    static let empty = PathDraft(
        editingPathID: nil,
        title: "",
        type: .ritual,
        description: "",
        steps: [""],
        frequency: .daily,
        showOnToday: false,
        weeklyWeekday: nil,
        scheduledWeekdays: []
    )

    init(
        editingPathID: UUID? = nil,
        title: String,
        type: PathType,
        description: String,
        steps: [String],
        frequency: Frequency,
        showOnToday: Bool,
        weeklyWeekday: Int? = nil,
        scheduledWeekdays: [Int] = []
    ) {
        self.editingPathID = editingPathID
        self.title = title
        self.type = type
        self.description = description
        self.steps = steps
        self.frequency = frequency
        self.showOnToday = showOnToday
        self.weeklyWeekday = weeklyWeekday
        self.scheduledWeekdays = scheduledWeekdays
    }

    init(path: PathModel) {
        editingPathID = path.id
        title = path.title
        type = path.type
        description = path.description
        steps = path.steps.map(\.title)
        frequency = path.frequency
        showOnToday = path.isPinned
        if path.frequency == .weekly, path.weeklyWeekday == nil {
            weeklyWeekday = Calendar.current.component(.weekday, from: path.createdAt)
        } else {
            weeklyWeekday = path.weeklyWeekday
        }
        scheduledWeekdays = path.scheduledWeekdays
    }
}

struct QuickNoteDraft {
    var editingNoteID: UUID?
    var text: String
    var tags: String
    var context: QuickNotePathOption

    static let empty = QuickNoteDraft(editingNoteID: nil, text: "", tags: "", context: .none)
}
