import Foundation

// iOS 15 backport: AppIntents is iOS 16+. All intent types are stubbed out.
// The WatchActions enum (in Shared) is populated by Companion at launch.
// Siri Shortcuts / App Intents are unavailable on iOS 15.

struct WatchNotNear: Error {
    var localizedDescription: String { "Your watch isn't connected right now." }
}

// MARK: - Intent stubs (compile-time references only; never invoked on iOS 15)

enum WatchMeasurement: String, CaseIterable {
    case heart, oxygen, skin, hrv, body, ecg
}

struct SetWatchDoNotDisturbIntent {
    var isOn: Bool
}
struct WatchFocusFilter {
    var isQuiet: Bool
}
struct WatchBatteryIntent {}
struct StepsIntent {}
struct MeasureOnWatchIntent {
    var kind: WatchMeasurement
}
struct BreatheOnWatchIntent {
    var minutes: Int
}
struct LatestReadingIntent {
    var kind: WatchMeasurement
}
struct SetWatchAlarmIntent {
    var time: Date
    var label: String
}
struct WatchShortcuts {
    static var appShortcuts: [Any] { [] }
}
struct SendTextToWatchIntent {
    var text: String
}
struct SendFileToWatchIntent {
    var file: Data
    var filename: String
    var type: String
}
