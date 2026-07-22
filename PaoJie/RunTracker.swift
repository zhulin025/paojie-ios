import CoreLocation
import Foundation

@MainActor
final class RunTracker: NSObject, ObservableObject, CLLocationManagerDelegate {
    enum State: Equatable { case idle, recording, paused, finishing }
    @Published var state: State = .idle
    @Published var locations: [CLLocation] = []
    @Published var elapsed: TimeInterval = 0
    @Published var authorization: CLAuthorizationStatus = .notDetermined
    @Published var evaluation = TerritoryEvaluation(state: .insufficient, polygon: [], area: 0, reason: "开始跑步后计算领土")
    @Published var completedRun: SavedRun?
    @Published var pendingAvailable = false
    let store: RunStore
    private let manager = CLLocationManager()
    private var timer: Timer?
    private var startedAt = Date()
    private var tick = 0

    init(store: RunStore) {
        self.store = store
        super.init()
        manager.delegate = self; manager.activityType = .fitness; manager.desiredAccuracy = kCLLocationAccuracyBest; manager.distanceFilter = 4
        manager.allowsBackgroundLocationUpdates = true; manager.pausesLocationUpdatesAutomatically = false
        authorization = manager.authorizationStatus
        pendingAvailable = store.loadPending() != nil
    }

    var isRunning: Bool { state == .recording || state == .paused }
    var coordinates: [CLLocationCoordinate2D] { locations.map(\.coordinate) }
    var distance: Double { zip(locations, locations.dropFirst()).reduce(0) { $0 + $1.0.distance(from: $1.1) } }
    var pace: String { guard distance > 50 else { return "--'--\"" }; let s = elapsed / (distance / 1000); return String(format: "%d'%02d\"", Int(s)/60, Int(s)%60) }

    func start() {
        if manager.authorizationStatus == .notDetermined { manager.requestWhenInUseAuthorization() }
        locations = []; elapsed = 0; startedAt = Date(); state = .recording; completedRun = nil
        manager.startUpdatingLocation(); startTimer()
    }

    func togglePause() { state == .paused ? resume() : pause() }
    func pause() { guard state == .recording else { return }; state = .paused; manager.stopUpdatingLocation() }
    func resume() { guard state == .paused else { return }; state = .recording; manager.startUpdatingLocation() }

    func finish() {
        guard isRunning else { return }
        state = .finishing; manager.stopUpdatingLocation(); timer?.invalidate(); timer = nil
        evaluation = TerritoryEngine.evaluate(locations)
        let runID = UUID(), territoryID = evaluation.state == .valid ? UUID() : nil
        let run = SavedRun(id: runID, startedAt: startedAt, endedAt: Date(), duration: elapsed, distance: distance, points: coordinates.map(CoordinatePoint.init), territoryID: territoryID, invalidReason: evaluation.reason, area: evaluation.area)
        let territory = territoryID.map { SavedTerritory(id: $0, runID: runID, createdAt: Date(), polygon: evaluation.polygon.map(CoordinatePoint.init), area: evaluation.area) }
        store.save(run: run, territory: territory); completedRun = run; state = .idle
    }

    func dismissSummary() { completedRun = nil }

    func restorePending() {
        guard let pending = store.loadPending() else { pendingAvailable = false; return }
        startedAt = pending.startedAt; elapsed = pending.elapsed
        locations = pending.points.enumerated().map { index, point in
            CLLocation(coordinate: point.coordinate, altitude: 0, horizontalAccuracy: 10, verticalAccuracy: 10, course: 0, speed: -1, timestamp: startedAt.addingTimeInterval(Double(index) * 5))
        }
        evaluation = TerritoryEngine.evaluate(locations); state = .paused; pendingAvailable = false; startTimer()
    }

    func discardPending() { store.clearPending(); pendingAvailable = false }

    func runDemo() {
        locations = []; elapsed = 0; startedAt = Date().addingTimeInterval(-360); state = .recording; completedRun = nil
        let c = DemoData.center
        let points: [CLLocationCoordinate2D] = [.point(c.latitude-0.004,c.longitude-0.004),.point(c.latitude+0.004,c.longitude-0.004),.point(c.latitude+0.004,c.longitude+0.004),.point(c.latitude-0.004,c.longitude+0.004),.point(c.latitude-0.004,c.longitude-0.004)]
        locations = points.enumerated().map { i,p in CLLocation(coordinate:p, altitude:0, horizontalAccuracy:5, verticalAccuracy:5, course:0, speed:2.7, timestamp:Date().addingTimeInterval(Double(i)*90)) }
        elapsed = 360; evaluation = TerritoryEngine.evaluate(locations); finish()
    }

    private func startTimer() {
        timer?.invalidate(); timer = .scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in Task { @MainActor in
            guard let self, self.state == .recording else { return }; self.elapsed += 1; self.tick += 1
            if self.tick % 5 == 0 { self.saveRecovery() }
        }}
    }
    private func saveRecovery() { store.savePending(.init(startedAt: startedAt, elapsed: elapsed, points: coordinates.map(CoordinatePoint.init))) }
    private func process(_ fresh: [CLLocation]) {
        guard state == .recording else { return }
        for point in fresh where point.horizontalAccuracy >= 0 && point.horizontalAccuracy <= 50 {
            if let last = locations.last {
                let dt = point.timestamp.timeIntervalSince(last.timestamp), gap = point.distance(from: last)
                if gap < 4 || (dt > 0 && gap / dt > 12) { continue }
            }
            locations.append(point)
        }
        evaluation = TerritoryEngine.evaluate(locations); saveRecovery()
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) { Task { @MainActor in authorization = manager.authorizationStatus } }
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) { Task { @MainActor in process(locations) } }
}
