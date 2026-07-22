import MapKit
import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var store: RunStore
    @State private var page = 0
    let pages = [("map.fill","把城市跑成你的主场","跑步或步行形成闭环，围住的区域会成为你的领土。"),("point.bottomleft.forward.to.point.topright.scurvepath","不必原路返回","回到起点附近，或让路线与自己相交，都可以形成领土。"),("lock.shield.fill","位置安全优先","默认隐藏精确起终点，不公开实时位置；不要为圈地进入危险或封闭道路。")]
    var body: some View {
        ZStack { Color.ink.ignoresSafeArea(); VStack(spacing:30) { Spacer(); Image(systemName:pages[page].0).font(.system(size:88)).foregroundStyle(Color.acid); Text(pages[page].1).font(.largeTitle.weight(.black)); Text(pages[page].2).font(.title3).foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal,30); Spacer(); HStack { ForEach(pages.indices,id:\.self){Circle().fill($0==page ? Color.acid:.gray).frame(width:8,height:8)} }; Button(page == pages.count-1 ? "进入跑界" : "下一步") { if page == pages.count-1 { store.hasCompletedOnboarding = true } else { withAnimation { page += 1 } } }.foregroundStyle(.black).font(.headline).frame(maxWidth:.infinity).padding(17).background(Color.acid,in:Capsule()).padding(.horizontal,24) }.padding(.bottom,30) }
    }
}

struct RunSummaryView: View {
    let run: SavedRun
    let done: () -> Void
    var body: some View {
        NavigationStack { ScrollView { VStack(spacing:24) {
            ZStack { RoundedRectangle(cornerRadius:28).fill(LinearGradient(colors:[run.area>0 ? Color.acid.opacity(0.5):.gray.opacity(0.3),Color.panel],startPoint:.top,endPoint:.bottom)).frame(height:260); Image(systemName:run.area>0 ? "flag.checkered.2.crossed":"figure.walk.motion").font(.system(size:76)).foregroundStyle(run.area>0 ? Color.acid:.secondary) }
            VStack(spacing:6){Text(run.area>0 ? "领土占领成功" : "跑步已保存").font(.largeTitle.weight(.black));Text(run.invalidReason ?? "新的边界已经写进你的地图").foregroundStyle(.secondary)}
            HStack { Metric(value:String(format:"%.2f",run.distance/1000),unit:"公里");Metric(value:clock(run.duration),unit:"时间");Metric(value:String(format:"%.2f",run.area/10_000),unit:"领土 万m²") }
            if run.area == 0 { Text("下次试着让路线回到起点 50 米内，或让末段与之前的路线相交。").font(.callout).foregroundStyle(.secondary).padding().background(Color.panel,in:RoundedRectangle(cornerRadius:16)) }
            Button("查看我的领土",action:done).foregroundStyle(.black).font(.headline).frame(maxWidth:.infinity).padding(17).background(Color.acid,in:Capsule())
        }.padding(20) }.background(Color.ink).toolbar { ToolbarItem(placement:.topBarTrailing){Button("完成",action:done)} } }
    }
    func clock(_ t:TimeInterval)->String{String(format:"%02d:%02d",Int(t)/60,Int(t)%60)}
}
