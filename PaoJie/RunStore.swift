import Foundation

@MainActor
final class RunStore: ObservableObject {
    @Published private(set) var runs: [SavedRun] = []
    @Published private(set) var territories: [SavedTerritory] = []
    @Published var hasCompletedOnboarding: Bool { didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: "onboarding.completed") } }

    private let runsURL: URL
    private let territoriesURL: URL
    private let pendingURL: URL

    init(directory: URL? = nil) {
        let base = directory ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("PaoJie", isDirectory: true)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        runsURL = base.appendingPathComponent("runs.json")
        territoriesURL = base.appendingPathComponent("territories.json")
        pendingURL = base.appendingPathComponent("pending-run.json")
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "onboarding.completed")
        runs = decode([SavedRun].self, from: runsURL) ?? []
        territories = decode([SavedTerritory].self, from: territoriesURL) ?? []
    }

    var totalArea: Double { territories.reduce(0) { $0 + $1.area } }
    var totalDistance: Double { runs.reduce(0) { $0 + $1.distance } }
    var xp: Int { Int(totalDistance / 1000 * 20 + totalArea / 1000) }
    var level: (name: String, progress: Double) {
        let levels = [("起跑者", 0), ("探路人", 300), ("街区先锋", 1000), ("城市游侠", 3000), ("城市领主", 8000)]
        let current = levels.last(where: { xp >= $0.1 }) ?? levels[0]
        guard let index = levels.firstIndex(where: { $0.0 == current.0 }), index < levels.count - 1 else { return (current.0, 1) }
        return (current.0, min(1, Double(xp - current.1) / Double(levels[index + 1].1 - current.1)))
    }

    func save(run: SavedRun, territory: SavedTerritory?) {
        runs.insert(run, at: 0)
        if let territory { territories.insert(territory, at: 0) }
        persist(); clearPending()
    }

    func delete(run: SavedRun) {
        runs.removeAll { $0.id == run.id }
        territories.removeAll { $0.runID == run.id }
        persist()
    }

    func savePending(_ pending: PendingRun) { encode(pending, to: pendingURL) }
    func loadPending() -> PendingRun? { decode(PendingRun.self, from: pendingURL) }
    func clearPending() { try? FileManager.default.removeItem(at: pendingURL) }
    func deleteAll() { runs = []; territories = []; persist(); clearPending() }

    private func persist() { encode(runs, to: runsURL); encode(territories, to: territoriesURL) }
    private func encode<T: Encodable>(_ value: T, to url: URL) { if let data = try? JSONEncoder().encode(value) { try? data.write(to: url, options: .atomic) } }
    private func decode<T: Decodable>(_ type: T.Type, from url: URL) -> T? { guard let data = try? Data(contentsOf: url) else { return nil }; return try? JSONDecoder().decode(type, from: data) }
}

