import MapKit
import SwiftUI

struct RunView: View {
    @EnvironmentObject var run: RunTracker
    @State private var camera: MapCameraPosition = .userLocation(fallback: .region(.init(center: DemoData.center, span: .init(latitudeDelta: 0.018, longitudeDelta: 0.018))))
    @State private var showFinish = false
    @State private var showRecovery = false

    var status: (String, Color) {
        if run.state == .paused { return ("已暂停 · 轨迹不会跨点连接", .orange) }
        switch run.evaluation.state {
        case .valid: return (String(format: "现在结束可获得 %.2f 万 m²", run.evaluation.area / 10_000), .acid)
        case .approaching(let meters): return ("距离闭环约 \(Int(meters)) 米", .yellow)
        case .poorGPS: return ("GPS 信号较弱，本段暂不计入", .red)
        case .insufficient: return (run.evaluation.reason ?? "继续跑出一个闭环", .secondary)
        }
    }

    var routeColor: Color { run.evaluation.state == .valid ? .acid : run.evaluation.state.isApproaching ? .yellow : .white }

    var body: some View {
        ZStack(alignment: .top) {
            Map(position: $camera) {
                ForEach(DemoData.territories) { zone in MapPolygon(coordinates: zone.points).foregroundStyle(zone.color.opacity(0.10)) }
                if run.coordinates.count > 1 { MapPolyline(coordinates: run.coordinates).stroke(routeColor, style: .init(lineWidth: 6, lineCap: .round, lineJoin: .round)) }
                if run.evaluation.state == .valid { MapPolygon(coordinates: run.evaluation.polygon).foregroundStyle(Color.acid.opacity(0.24)).stroke(Color.acid, lineWidth: 2) }
                UserAnnotation()
            }.mapStyle(.standard(elevation: .realistic, emphasis: .muted)).mapControls { MapUserLocationButton() }

            VStack {
                HStack { Text(run.isRunning ? "正在圈地" : "准备出征").font(.title.bold()); Spacer(); Text(status.0).lineLimit(2).font(.caption.bold()).foregroundStyle(status.1).padding(9).background(.thinMaterial,in:Capsule()) }.padding(18)
                Spacer()
                VStack(spacing: 16) {
                    HStack { Metric(value: String(format:"%.2f",run.distance/1000), unit:"公里"); Metric(value: clock(run.elapsed),unit:"时间"); Metric(value:run.pace,unit:"平均配速") }
                    if run.isRunning {
                        HStack(spacing: 12) {
                            Button(action: run.togglePause) { Label(run.state == .paused ? "继续" : "暂停", systemImage: run.state == .paused ? "play.fill" : "pause.fill").frame(maxWidth:.infinity).padding(.vertical,15).background(Color.white.opacity(0.13),in:Capsule()) }
                            Button { showFinish = true } label: { Text("结束").frame(maxWidth:.infinity).padding(.vertical,15).background(Color.red,in:Capsule()) }
                        }.font(.headline).foregroundStyle(.white)
                    } else {
                        Button(action: run.start) { Text("开始跑步").font(.headline).foregroundStyle(.black).frame(maxWidth:.infinity).padding(.vertical,17).background(Color.acid,in:Capsule()) }
                        Button("不出门，体验一条演示路线") { run.runDemo() }.font(.caption).foregroundStyle(.secondary)
                    }
                }.padding(20).background(.ultraThinMaterial,in:RoundedRectangle(cornerRadius:28))
            }.padding(.bottom, run.isRunning ? 24 : 96).padding(.horizontal,16)
        }.onAppear { showRecovery = run.pendingAvailable }
        .confirmationDialog("发现一条未完成的跑步", isPresented: $showRecovery) { Button("恢复记录") { run.restorePending() }; Button("丢弃记录", role: .destructive) { run.discardPending() } } message: { Text("上次记录可能被系统中断，可以从暂停状态继续。") }
        .confirmationDialog("结束这次跑步？", isPresented: $showFinish) { Button("结束并结算", role: .destructive) { run.finish() }; Button("继续跑", role: .cancel) {} } message: { Text(run.evaluation.state == .valid ? "当前路线已经形成有效领土。" : "当前路线尚未形成有效领土，但跑步记录仍会保存。") }
    }
    func clock(_ t: TimeInterval) -> String { String(format:"%02d:%02d",Int(t)/60,Int(t)%60) }
}

private extension TerritoryEvaluation.State { var isApproaching: Bool { if case .approaching = self { return true }; return false } }
struct Metric: View { let value:String; let unit:String; var body: some View { VStack(spacing:4){ Text(value).font(.title3.bold().monospacedDigit()); Text(unit).font(.caption2).foregroundStyle(.secondary) }.frame(maxWidth:.infinity) } }
