import MapKit
import SwiftUI

struct PageTitle: View {
    let title: String, sub: String
    var body: some View { HStack { VStack(alignment:.leading){ Text(title).font(.largeTitle.weight(.black)); Text(sub).foregroundStyle(.secondary) }; Spacer() }.padding(.horizontal,20).padding(.top,16) }
}

struct ArenaView: View {
    @EnvironmentObject var store: RunStore
    var body: some View {
        ScrollView {
            PageTitle(title:"我的赛季",sub:"v0.2 · 单城内测")
            VStack(spacing:14) {
                HStack { Metric(value:String(format:"%.2f",store.totalArea/10_000),unit:"领土 万m²");Metric(value:String(format:"%.1f",store.totalDistance/1000),unit:"总公里");Metric(value:"\(store.runs.count)",unit:"跑步次数") }.padding(20).background(Color.panel,in:RoundedRectangle(cornerRadius:22))
                VStack(alignment:.leading,spacing:12){ Text("本周目标").font(.title2.bold()); ProgressView(value:min(store.totalDistance/10_000,1)).tint(.acid);Text("累计跑满 10 公里").font(.caption).foregroundStyle(.secondary) }.padding(20).background(Color.panel,in:RoundedRectangle(cornerRadius:22))
                Label("真人排行榜将在单城联机测试开放",systemImage:"person.3.fill").foregroundStyle(.secondary).padding(20)
            }.padding(16)
        }.padding(.bottom,90).background(Color.ink)
    }
}

struct HistoryView: View {
    @EnvironmentObject var store: RunStore
    var body: some View {
        NavigationStack { ScrollView {
            PageTitle(title:"跑步记录",sub:"每一次出发都在改写地图")
            if store.runs.isEmpty { ContentUnavailableView("还没有跑步记录",systemImage:"figure.run",description:Text("去跑步页开始，或者先体验演示路线。")) .padding(.top,100) }
            else { LazyVStack(spacing:12) { ForEach(store.runs) { run in NavigationLink { RunDetailView(run:run) } label: { RunRow(run:run) }.buttonStyle(.plain) } }.padding(16) }
        }.padding(.bottom,90).background(Color.ink) }
    }
}

struct RunRow: View {
    let run: SavedRun
    var body: some View { HStack { Circle().fill(run.area>0 ? Color.acid:.gray).frame(width:48,height:48).overlay(Image(systemName:run.area>0 ? "flag.fill":"figure.run").foregroundStyle(.black)); VStack(alignment:.leading,spacing:5){Text(run.startedAt.formatted(date:.abbreviated,time:.shortened)).bold();Text(String(format:"%.2f km · %.2f 万m²",run.distance/1000,run.area/10_000)).font(.caption).foregroundStyle(.secondary)};Spacer();Image(systemName:"chevron.right").foregroundStyle(.secondary) }.padding(16).background(Color.panel,in:RoundedRectangle(cornerRadius:18)) }
}

struct RunDetailView: View {
    @EnvironmentObject var store: RunStore
    @Environment(\.dismiss) var dismiss
    let run: SavedRun
    @State private var camera: MapCameraPosition = .automatic
    var body: some View { VStack { Map(position:$camera){if run.points.count>1{MapPolyline(coordinates:run.points.map(\.coordinate)).stroke(Color.acid,lineWidth:5)};if run.area>0{MapPolygon(coordinates:run.points.map(\.coordinate)).foregroundStyle(Color.acid.opacity(0.25))}}.frame(height:360);HStack{Metric(value:String(format:"%.2f",run.distance/1000),unit:"公里");Metric(value:String(format:"%.2f",run.area/10_000),unit:"万m²")}.padding();Spacer();Button("删除这次跑步",role:.destructive){store.delete(run:run);dismiss()}.padding()}.background(Color.ink).navigationTitle("跑步详情") }
}

struct ProfileView: View {
    @EnvironmentObject var store: RunStore
    @State private var confirmDelete = false
    var body: some View { ScrollView { PageTitle(title:"我的",sub:"把城市跑成你的主场");VStack(spacing:18){Circle().fill(Color.acid).frame(width:88,height:88).overlay(Text("跑").font(.largeTitle.weight(.black)).foregroundStyle(.black));Text("城市漫游者").font(.title2.bold());Text("\(store.level.name) · \(store.xp) XP").foregroundStyle(.secondary);ProgressView(value:store.level.progress).tint(.acid).padding(.horizontal,30);HStack{Metric(value:String(format:"%.2f",store.totalArea/1_000_000),unit:"领土 km²");Metric(value:String(format:"%.1f",store.totalDistance/1000),unit:"总公里");Metric(value:"\(store.territories.count)",unit:"领土块数")};VStack(spacing:0){row("lock.shield","隐私保护","起终点默认隐藏");row("location.slash","实时位置","从不公开");Button{confirmDelete=true}label:{row("trash","删除运动数据","不可恢复")}.buttonStyle(.plain)}.background(Color.panel,in:RoundedRectangle(cornerRadius:20))}.padding(20)}.padding(.bottom,90).background(Color.ink).confirmationDialog("删除全部运动数据？",isPresented:$confirmDelete){Button("全部删除",role:.destructive){store.deleteAll()};Button("取消",role:.cancel){}} }
    func row(_ icon:String,_ a:String,_ b:String)->some View{HStack{Image(systemName:icon).foregroundStyle(Color.acid).frame(width:30);Text(a).bold();Spacer();Text(b).font(.caption).foregroundStyle(.secondary);Image(systemName:"chevron.right").foregroundStyle(.secondary)}.padding(17)}
}
