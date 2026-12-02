import AppKit

/// Makes sure only one Ember runs at a time. Two copies (for example the installed app and a
/// development build that Spotlight offered) would both hold power assertions and both manage
/// the `disablesleep` flag.
///
/// The copy that is already running wins. A newly started copy asks it to show its settings
/// window, which is what opening Ember again normally does, and then quits before touching
/// anything. A distributed notification is used rather than an Apple event, because sending
/// Apple events to another process would make macOS ask for automation permission.
enum SingleInstance {
    static let showSettingsNotification = Notification.Name("dev.ember.Ember.showSettings")

    /// True if another Ember process is running.
    static func anotherInstanceIsRunning() -> Bool {
        let me = ProcessInfo.processInfo.processIdentifier
        let bundleID = Bundle.main.bundleIdentifier ?? "dev.ember.Ember"
        return NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
            .contains { $0.processIdentifier != me && !$0.isTerminated }
    }

    /// Ask the running copy to show its settings window.
    static func askRunningInstanceToShowSettings() {
        DistributedNotificationCenter.default().postNotificationName(
            showSettingsNotification,
            object: nil,
            userInfo: nil,
            deliverImmediately: true
        )
    }
}
