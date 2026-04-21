import Foundation

enum AppTab: Int, CaseIterable, Codable, Hashable {
    case today = 0
    case paths
    case archive

    var title: String {
        switch self {
        case .today: return "Today"
        case .paths: return "Paths"
        case .archive: return "Archive"
        }
    }

    var fallbackIcon: String {
        switch self {
        case .today: return "Capa_1_1"
        case .paths: return "Frame 2"
        case .archive: return "Frame 1"
        }
    }
}

enum PathType: String, CaseIterable, Codable, Hashable {
    case walk = "Walk"
    case ritual = "Ritual"
    case habit = "Habit"

    var assetName: String {
        switch self {
        case .walk: return "Capa_1_1"
        case .ritual: return "Frame 2"
        case .habit: return "Frame 1"
        }
    }
}

enum Frequency: String, CaseIterable, Codable, Hashable {
    case daily = "Daily"
    case weekly = "Weekly"
    case scheduled = "Scheduled"
}

enum SessionStatus: String, Codable, Hashable {
    case notStarted
    case inProgress
    case completed
}

enum ArchiveSegment: String, CaseIterable, Codable, Hashable {
    case all = "All"
    case notes = "Notes"
    case sessions = "Sessions"
}

enum QuickNotePathOption: String, CaseIterable, Codable, Hashable {
    case none = "No Path"
    case current = "Current Path"
    case last = "Last Path"
}

struct PathStep: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
}

struct PathModel: Identifiable, Hashable {
    var id: UUID = UUID()
    var title: String
    var type: PathType
    var description: String
    var steps: [PathStep]
    var frequency: Frequency
    var isPinned: Bool
    var createdAt: Date = .now
    var updatedAt: Date = .now
    
    var weeklyWeekday: Int?
   
    var scheduledWeekdays: [Int]

    init(
        id: UUID = UUID(),
        title: String,
        type: PathType,
        description: String,
        steps: [PathStep],
        frequency: Frequency,
        isPinned: Bool,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        weeklyWeekday: Int? = nil,
        scheduledWeekdays: [Int] = []
    ) {
        self.id = id
        self.title = title
        self.type = type
        self.description = description
        self.steps = steps
        self.frequency = frequency
        self.isPinned = isPinned
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.weeklyWeekday = weeklyWeekday
        self.scheduledWeekdays = scheduledWeekdays
    }

  
    func isActiveToday(calendar: Calendar = .current, now: Date = .now) -> Bool {
        let weekday = calendar.component(.weekday, from: now)
        switch frequency {
        case .daily:
            return true
        case .weekly:
            let target = weeklyWeekday ?? calendar.component(.weekday, from: createdAt)
            return weekday == target
        case .scheduled:
            if scheduledWeekdays.isEmpty { return true }
            return Set(scheduledWeekdays).contains(weekday)
        }
    }

   
    func appearsInTodayLists(calendar: Calendar = .current, now: Date = .now) -> Bool {
        if calendar.isDate(createdAt, inSameDayAs: now) {
            return true
        }
        return isActiveToday(calendar: calendar, now: now)
    }

    func scheduleSummary(calendar: Calendar = .current) -> String {
        let symbols = calendar.shortWeekdaySymbols
        switch frequency {
        case .daily:
            return frequency.rawValue
        case .weekly:
            let w = weeklyWeekday ?? calendar.component(.weekday, from: createdAt)
            guard (1...7).contains(w) else { return frequency.rawValue }
            return "Weekly · \(symbols[w - 1])"
        case .scheduled:
            if scheduledWeekdays.isEmpty { return frequency.rawValue }
            let labels = scheduledWeekdays.sorted().compactMap { d -> String? in
                guard (1...7).contains(d) else { return nil }
                return symbols[d - 1]
            }
            return labels.isEmpty ? frequency.rawValue : labels.joined(separator: ", ")
        }
    }
}

extension PathModel: Codable {
    enum CodingKeys: String, CodingKey {
        case id, title, type, description, steps, frequency, isPinned, createdAt, updatedAt
        case weeklyWeekday, scheduledWeekdays
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        type = try c.decode(PathType.self, forKey: .type)
        description = try c.decode(String.self, forKey: .description)
        steps = try c.decode([PathStep].self, forKey: .steps)
        frequency = try c.decode(Frequency.self, forKey: .frequency)
        isPinned = try c.decode(Bool.self, forKey: .isPinned)
        createdAt = try c.decodeIfPresent(Date.self, forKey: .createdAt) ?? .now
        updatedAt = try c.decodeIfPresent(Date.self, forKey: .updatedAt) ?? .now
        weeklyWeekday = try c.decodeIfPresent(Int.self, forKey: .weeklyWeekday)
        scheduledWeekdays = try c.decodeIfPresent([Int].self, forKey: .scheduledWeekdays) ?? []
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encode(type, forKey: .type)
        try c.encode(description, forKey: .description)
        try c.encode(steps, forKey: .steps)
        try c.encode(frequency, forKey: .frequency)
        try c.encode(isPinned, forKey: .isPinned)
        try c.encode(createdAt, forKey: .createdAt)
        try c.encode(updatedAt, forKey: .updatedAt)
        try c.encodeIfPresent(weeklyWeekday, forKey: .weeklyWeekday)
        try c.encode(scheduledWeekdays, forKey: .scheduledWeekdays)
    }
}

struct SessionModel: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var pathID: UUID
    var startedAt: Date = .now
    var finishedAt: Date?
    var status: SessionStatus
    var completedStepIDs: [UUID]
    var isFavorite: Bool = false
}

struct QuickNoteModel: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var text: String
    var tags: [String]
    var context: QuickNotePathOption
    var linkedPathID: UUID?
    var linkedSessionID: UUID?
    var isFavorite: Bool
    var createdAt: Date = .now
}

struct AppStateSnapshot: Codable {
    var didCompleteOnboarding: Bool
    var paths: [PathModel]
    var sessions: [SessionModel]
    var notes: [QuickNoteModel]
}

enum ArchiveEntryType: Hashable {
    case note
    case session
}

struct ArchiveItemViewData: Identifiable {
    let id: UUID
    let icon: String
    let title: String
    let category: String?
    let description: String?
    let noteTags: [String]
    let isFavorite: Bool
    let primaryTag: (String, String)?
    let secondaryTag: (String, String)?
    let type: ArchiveEntryType
    let date: Date
}
