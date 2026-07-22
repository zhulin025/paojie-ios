# 跑界（中国版圈地跑步 App 原型）

一个基于 SwiftUI、MapKit 和 CoreLocation 的 iPhone 原生原型：跑步轨迹闭环后形成领土，并在同一张城市地图上展示玩家、战队之间的持续争夺。

## 本地运行

1. 用 Xcode 打开 `PaoJie.xcodeproj`。
2. 选择任意 iPhone 模拟器，运行 `PaoJie`。
3. 模拟器里可在 Features → Location 选择路线；真机运行时需允许定位。

也可以先做编译检查：

```bash
xcodebuild -project PaoJie.xcodeproj -scheme PaoJie \
  -sdk iphonesimulator -configuration Debug build CODE_SIGNING_ALLOWED=NO
```

## v0.2 已实现

- 中国城市语境的暗色领土地图（示例中心为北京奥体区域）
- 多玩家彩色领土、我的领地筛选、战队筛选
- 可暂停/恢复的实时跑步状态机、距离、时间、配速和轨迹绘制
- 回到起点与轨迹自交两种闭环判定、跑中状态提示和面积计算
- 跑后结算、真实领土持久化、跑步历史与删除
- JSON 原子落盘、未完成跑步恢复和离线本地保存
- 五级 XP 成长、个人赛季统计和最近 7 天领土筛选
- 三页新手引导、定位权限说明、隐私与安全入口
- 无需外出的演示路线，可完整验证圈地与结算流程

几何回归检查：

```bash
swiftc PaoJie/TerritoryEngine.swift Tests/main.swift -o /tmp/paojie-engine-test
/tmp/paojie-engine-test
```

## 地图选型

MVP 选择 Apple MapKit，而不是百度/高德：iOS 原生集成、无需第三方 API Key，适合先验证玩法。正式商业发布仍需完成 Apple Developer 账号、隐私政策、定位权限说明、个人信息保护和后台定位用途审核。

详见 [地图与开源调研.md](./地图与开源调研.md)。
