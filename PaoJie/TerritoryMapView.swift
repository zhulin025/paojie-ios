import MapKit
import SwiftUI

struct TerritoryMapView: View {
    @EnvironmentObject var store: RunStore
    @State private var camera: MapCameraPosition = .region(.init(center: DemoData.center, span: .init(latitudeDelta: 0.045, longitudeDelta: 0.045)))
    @State private var filter = 0

    var body: some View {
        ZStack(alignment: .top) {
            Map(position: $camera) {
                if filter == 0 { ForEach(DemoData.territories) { zone in MapPolygon(coordinates: zone.points).foregroundStyle(zone.color.opacity(0.30)).stroke(zone.color.opacity(0.8), lineWidth: 1.5) } }
                ForEach(store.territories.filter { filter != 2 || $0.createdAt > Date().addingTimeInterval(-7 * 86_400) }) { zone in MapPolygon(coordinates: zone.polygon.map(\.coordinate)).foregroundStyle(Color.acid.opacity(0.38)).stroke(Color.acid, lineWidth: 2) }
            }.mapStyle(.standard(elevation: .flat, emphasis: .muted, pointsOfInterest: .excludingAll)).mapControls { MapCompass() }
            VStack(spacing: 12) {
                HStack { VStack(alignment: .leading, spacing: 2) { Text("跑界").font(.system(size: 28, weight: .black)); Text("北京 · 奥体内测区").font(.caption).foregroundStyle(.secondary) }; Spacer(); Circle().fill(Color.acid).frame(width: 42,height:42).overlay(Image(systemName:"shield.fill").foregroundStyle(.black)) }
                Picker("地图筛选", selection: $filter) { Text("全城预览").tag(0); Text("我的领土").tag(1); Text("最近 7 天").tag(2) }.pickerStyle(.segmented)
            }.padding(.horizontal, 18).padding(.top, 8)
            VStack { Spacer(); HStack { VStack(alignment:.leading,spacing:4) { Text("我的等级").font(.caption).foregroundStyle(.secondary); Text(store.level.name).font(.title2.bold()); ProgressView(value:store.level.progress).tint(.acid).frame(width:120) }; Spacer(); VStack(alignment:.trailing,spacing:4) { Text("我的领土").font(.caption).foregroundStyle(.secondary); Text(String(format:"%.2f km²",store.totalArea/1_000_000)).font(.title2.bold()); Text("共 \(store.territories.count) 块").font(.caption).foregroundStyle(.orange) } }.padding(16).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22)) }.padding(.horizontal,16).padding(.bottom,96)
        }
    }
}
