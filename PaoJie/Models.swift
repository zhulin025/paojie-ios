import CoreLocation
import Foundation
import SwiftUI

struct CoordinatePoint: Codable, Hashable {
    let latitude: Double
    let longitude: Double
    init(_ coordinate: CLLocationCoordinate2D) { latitude = coordinate.latitude; longitude = coordinate.longitude }
    var coordinate: CLLocationCoordinate2D { .init(latitude: latitude, longitude: longitude) }
}

struct SavedRun: Codable, Identifiable, Hashable {
    let id: UUID
    let startedAt: Date
    let endedAt: Date
    let duration: TimeInterval
    let distance: Double
    let points: [CoordinatePoint]
    let territoryID: UUID?
    let invalidReason: String?
    var area: Double
}

struct SavedTerritory: Codable, Identifiable, Hashable {
    let id: UUID
    let runID: UUID
    let createdAt: Date
    let polygon: [CoordinatePoint]
    let area: Double
}

struct PendingRun: Codable {
    let startedAt: Date
    let elapsed: TimeInterval
    let points: [CoordinatePoint]
}

struct Territory: Identifiable {
    let id: UUID
    let owner: String
    let crew: String
    let color: Color
    let points: [CLLocationCoordinate2D]
}

extension CLLocationCoordinate2D {
    static func point(_ lat: Double, _ lon: Double) -> Self { .init(latitude: lat, longitude: lon) }
}

enum DemoData {
    static let center = CLLocationCoordinate2D.point(39.9912, 116.3924)
    static let territories: [Territory] = [
        .init(id: UUID(), owner: "演示对手", crew: "朝阳疾风", color: .cyan, points: [.point(39.990,116.386),.point(39.992,116.397),.point(39.985,116.403),.point(39.981,116.393)]),
        .init(id: UUID(), owner: "演示对手", crew: "海淀夜跑", color: .violet, points: [.point(40.002,116.390),.point(40.008,116.398),.point(40.003,116.408),.point(39.999,116.400)]),
        .init(id: UUID(), owner: "演示对手", crew: "东城飞驰", color: .orange, points: [.point(39.990,116.374),.point(39.997,116.382),.point(39.990,116.386),.point(39.983,116.380)])
    ]
}

extension Color {
    static let acid = Color(red: 0.91, green: 1, blue: 0.18)
    static let ink = Color(red: 0.035, green: 0.045, blue: 0.055)
    static let panel = Color(red: 0.08, green: 0.095, blue: 0.105)
    static let cyan = Color(red: 0.16, green: 0.85, blue: 0.91)
    static let violet = Color(red: 0.52, green: 0.40, blue: 0.95)
}

