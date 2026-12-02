import AppKit

/// SwiftUI's `MenuBarExtra` opens its menu on a left click only and ignores right clicks.
/// Many menu bar items open on either button, and a right click is often what people try
/// first, so Ember turns a right click on its own menu bar item into a left click.
@MainActor
enum StatusItemRightClick {
    private static var monitor: Any?

    static func install() {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.rightMouseDown]) { event in
            let window = event.window
            let handled = MainActor.assumeIsolated { openMenu(from: window) }
            return handled ? nil : event
        }
    }

    /// Clicks Ember's status bar button if the right click landed on it.
    private static func openMenu(from window: NSWindow?) -> Bool {
        guard
            let window,
            window.className.contains("StatusBarWindow"),
            let button = statusBarButton(in: window.contentView)
        else { return false }
        button.performClick(nil)
        return true
    }

    private static func statusBarButton(in view: NSView?) -> NSStatusBarButton? {
        guard let view else { return nil }
        if let button = view as? NSStatusBarButton { return button }
        for subview in view.subviews {
            if let button = statusBarButton(in: subview) { return button }
        }
        return nil
    }
}
