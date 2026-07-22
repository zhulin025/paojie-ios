import SwiftUI

struct RootView: View {
    @EnvironmentObject var run: RunTracker
    @EnvironmentObject var store: RunStore
    @State private var tab = 0
    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case 0: TerritoryMapView()
                case 1: ArenaView()
                case 2: RunView()
                case 3: HistoryView()
                default: ProfileView()
                }
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
            if !run.isRunning { BottomBar(tab: $tab) }
        }
        .background(Color.ink)
        .onAppear {
            if ProcessInfo.processInfo.arguments.contains("--ui-demo") {
                store.hasCompletedOnboarding = true
                if store.runs.isEmpty { run.runDemo() }
            }
        }
        .fullScreenCover(isPresented: Binding(get: { !store.hasCompletedOnboarding }, set: { if !$0 { store.hasCompletedOnboarding = true } })) { OnboardingView() }
        .sheet(item: $run.completedRun) { result in RunSummaryView(run: result) { run.dismissSummary(); tab = 0 } }
    }
}

struct BottomBar: View {
    @Binding var tab: Int
    let items = [("map.fill","领土"),("trophy.fill","赛季"),("figure.run","跑步"),("clock.arrow.circlepath","记录"),("person.crop.circle.fill","我的")]
    var body: some View {
        HStack {
            ForEach(items.indices, id: \.self) { i in
                Button { withAnimation(.snappy) { tab = i } } label: {
                    VStack(spacing: 5) { Image(systemName: items[i].0).font(.system(size: 20, weight: .bold)); Text(items[i].1).font(.caption2.weight(.semibold)) }
                        .foregroundStyle(tab == i ? Color.acid : .gray).frame(maxWidth: .infinity)
                }
            }
        }.padding(.top, 13).padding(.bottom, 25).background(.ultraThinMaterial)
    }
}
