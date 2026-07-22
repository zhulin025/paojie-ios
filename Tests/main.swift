import CoreLocation
import Foundation

func location(_ latitude: Double, _ longitude: Double, _ seconds: Double) -> CLLocation {
    CLLocation(coordinate: .init(latitude: latitude, longitude: longitude), altitude: 0, horizontalAccuracy: 5, verticalAccuracy: 5, course: 0, speed: 2.5, timestamp: Date(timeIntervalSince1970: seconds))
}

let c = CLLocationCoordinate2D(latitude: 39.9912, longitude: 116.3924)
let rectangle = [
    location(c.latitude - 0.004, c.longitude - 0.004, 0),
    location(c.latitude + 0.004, c.longitude - 0.004, 100),
    location(c.latitude + 0.004, c.longitude + 0.004, 200),
    location(c.latitude - 0.004, c.longitude + 0.004, 300),
    location(c.latitude - 0.004, c.longitude - 0.004, 400)
]
let valid = TerritoryEngine.evaluate(rectangle)
precondition(valid.state == .valid, "闭合矩形应形成领土")
precondition(valid.area > 500_000, "闭合矩形面积计算异常")

let open = Array(rectangle.prefix(4))
let invalid = TerritoryEngine.evaluate(open)
precondition(invalid.state != .valid, "开放路线不应形成领土")

let cross = [
    location(c.latitude - 0.004, c.longitude - 0.004, 0),
    location(c.latitude + 0.004, c.longitude + 0.004, 100),
    location(c.latitude + 0.004, c.longitude - 0.004, 200),
    location(c.latitude - 0.004, c.longitude + 0.004, 300),
    location(c.latitude + 0.005, c.longitude + 0.005, 400)
]
precondition(TerritoryEngine.latestSelfIntersectionLoop(cross.map(\.coordinate)) != nil, "自交路线应识别闭环")
print("TerritoryEngine checks passed: closed, open, self-intersection")
