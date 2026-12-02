import SwiftUI

@main
struct EmberApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra {
            MenuContent(model: delegate.model)
        } label: {
            Image(systemName: delegate.model.menuBarSymbol)
        }
        .menuBarExtraStyle(.menu)
    }
}

/// Owns the model and the settings window. Opening Ember again while it is running (from
/// Applications, Spotlight or Launchpad) shows the settings window, so the settings stay
/// reachable even when a menu bar manager or the notch hides Ember's menu bar item.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let model: AppModel
    private var settingsWindow: NSWindow?
    private var showSettingsObserver: NSObjectProtocol?

    override init() {
        // Checked before the model exists, so a second copy never touches power settings.
        if SingleInstance.anotherInstanceIsRunning() {
            SingleInstance.askRunningInstanceToShowSettings()
            exit(0)
        }
        model = AppModel()
        super.init()
        showSettingsObserver = DistributedNotificationCenter.default().addObserver(
            forName: SingleInstance.showSettingsNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.showSettings() }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showSettings()
        return true
    }

    func showSettings() {
        if settingsWindow == nil {
            let controller = NSHostingController(rootView: SettingsView(model: model))
            controller.sizingOptions = [.preferredContentSize]
            let window = NSWindow(contentViewController: controller)
            window.title = "Ember"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }
}

/// The menu's contents laid out as a window.
private struct SettingsView: View {
    let model: AppModel

    var body: some View {
        Form {
            MenuContent(model: model)
        }
        .formStyle(.grouped)
        // Fixed size that fits small laptop screens; the form scrolls when it is longer.
        .frame(width: 440, height: 620)
    }
}
