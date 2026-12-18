import Foundation

// What Siri, Shortcuts and controls can ask for. The app fills these in when it starts.
// On iOS 15, AppIntents is unavailable so these are only used via direct Swift calls.
@MainActor
enum WatchActions {
    static var findWatch: ((Bool) async -> Bool)?
    static var setDoNotDisturb: ((Bool) -> Void)?
    static var measure: ((String, Int) -> Bool)?
    static var setAlarm: ((Int, Int, String) -> Bool)?
}

struct WatchNotNear: Error {
    var localizedDescription: String { "Your watch isn't connected right now." }
}
