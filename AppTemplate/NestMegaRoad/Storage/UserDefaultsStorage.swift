import Foundation

final class UserDefaultsStorage {
    private let defaults: UserDefaults
    private let snapshotKey = "nestMegaRoad.snapshot"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadSnapshot() -> AppStateSnapshot? {
        guard let data = defaults.data(forKey: snapshotKey) else {
            return nil
        }

        return try? JSONDecoder().decode(AppStateSnapshot.self, from: data)
    }

    func saveSnapshot(_ snapshot: AppStateSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else {
            return
        }

        defaults.set(data, forKey: snapshotKey)
    }
}
