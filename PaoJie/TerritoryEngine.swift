import CoreLocation
import Foundation

struct TerritoryEvaluation {
    enum State: Equatable { case insufficient, approaching(Double), valid, poorGPS }
    let state: State
    let polygon: [CLLocationCoordinate2D]
    let area: Double
    let reason: String?
}

enum TerritoryEngine {
    static let minimumDistance = 300.0
    static let minimumArea = 2_000.0
    static let closeDistance = 50.0
    static let approachingDistance = 150.0

    static func evaluate(_ locations: [CLLocation]) -> TerritoryEvaluation {
        guard locations.count >= 4 else { return .init(state: .insufficient, polygon: [], area: 0, reason: "轨迹点太少") }
        let distance = zip(locations, locations.dropFirst()).reduce(0) { $0 + $1.0.distance(from: $1.1) }
        guard distance >= minimumDistance else { return .init(state: .insufficient, polygon: [], area: 0, reason: "至少完成 300 米") }
        let coordinates = locations.map(\.coordinate)
        var polygon: [CLLocationCoordinate2D] = []
        let startGap = locations.first!.distance(from: locations.last!)
        if startGap <= closeDistance { polygon = coordinates }
        else if let loop = latestSelfIntersectionLoop(coordinates) { polygon = loop }
        else if startGap <= approachingDistance { return .init(state: .approaching(startGap), polygon: [], area: 0, reason: nil) }
        else { return .init(state: .insufficient, polygon: [], area: 0, reason: "路线还没有形成闭环") }
        let area = area(of: polygon)
        guard area >= minimumArea else { return .init(state: .insufficient, polygon: polygon, area: area, reason: "围合面积需要至少 2,000 m²") }
        return .init(state: .valid, polygon: simplify(polygon, toleranceMeters: 3), area: area, reason: nil)
    }

    static func area(of coordinates: [CLLocationCoordinate2D]) -> Double {
        guard coordinates.count > 2 else { return 0 }
        let latitude = coordinates.map(\.latitude).reduce(0, +) / Double(coordinates.count)
        let mLat = 111_320.0, mLon = mLat * cos(latitude * .pi / 180)
        let pts = coordinates.map { ($0.longitude * mLon, $0.latitude * mLat) }
        return abs(pts.indices.reduce(0) { sum, i in let n = pts[(i + 1) % pts.count]; return sum + pts[i].0 * n.1 - n.0 * pts[i].1 }) / 2
    }

    static func latestSelfIntersectionLoop(_ points: [CLLocationCoordinate2D]) -> [CLLocationCoordinate2D]? {
        guard points.count >= 5 else { return nil }
        for i in stride(from: points.count - 2, through: 2, by: -1) {
            for j in 0..<(i - 1) {
                if let cross = intersection(points[j], points[j + 1], points[i], points[i + 1]) {
                    return [cross] + Array(points[(j + 1)...i]) + [cross]
                }
            }
        }
        return nil
    }

    private static func intersection(_ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D, _ c: CLLocationCoordinate2D, _ d: CLLocationCoordinate2D) -> CLLocationCoordinate2D? {
        let den = (a.longitude-b.longitude)*(c.latitude-d.latitude) - (a.latitude-b.latitude)*(c.longitude-d.longitude)
        guard abs(den) > 1e-12 else { return nil }
        let t = ((a.longitude-c.longitude)*(c.latitude-d.latitude) - (a.latitude-c.latitude)*(c.longitude-d.longitude)) / den
        let u = -((a.longitude-b.longitude)*(a.latitude-c.latitude) - (a.latitude-b.latitude)*(a.longitude-c.longitude)) / den
        guard t > 0, t < 1, u > 0, u < 1 else { return nil }
        return .init(latitude: a.latitude + t*(b.latitude-a.latitude), longitude: a.longitude + t*(b.longitude-a.longitude))
    }

    static func simplify(_ points: [CLLocationCoordinate2D], toleranceMeters: Double) -> [CLLocationCoordinate2D] {
        guard points.count > 3 else { return points }
        var result = [points[0]]
        for point in points.dropFirst().dropLast() {
            if CLLocation(latitude: point.latitude, longitude: point.longitude).distance(from: CLLocation(latitude: result.last!.latitude, longitude: result.last!.longitude)) >= toleranceMeters { result.append(point) }
        }
        result.append(points.last!); return result
    }
}
