import SwiftUI

@main
struct PaoJieApp: App {
    @StateObject private var store: RunStore
    @StateObject private var run: RunTracker

    init() {
        let store = RunStore()
        _store = StateObject(wrappedValue: store)
        _run = StateObject(wrappedValue: RunTracker(store: store))
    }

    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(run).environmentObject(store).preferredColorScheme(.dark)
        }
    }
}
