#if os(macOS)
import AppKit
import SettingsUI
import SwiftUI
import Testing

@MainActor
struct SettingsScrollEdgeTests {
    @Test(arguments: [false, true])
    func detailScrollsUnderToolbar(transparent: Bool) throws {
        func browser(_ selection: Int) -> some View {
            SettingsBrowser(selection: .constant(selection), groups: [
                SettingsPaneGroup("Application", panes: [
                    SettingsPane("General", systemImage: "gearshape", color: .gray, id: 1),
                    SettingsPane("About", systemImage: "info.circle", color: .blue, id: 2)
                ])
            ]) { pane in
                if pane == 1 {
                    SettingsForm {
                        Section("Options") {
                            ForEach(0..<20) { index in
                                Toggle("Setting \(index)", isOn: .constant(false))
                            }
                        }
                    }
                    .navigationSubtitle("Status")
                } else {
                    Text("About")
                }
            }
        }

        // The borderless window used by the image snapshots has no toolbar safe area.
        let window = NSWindow(
            contentRect: NSRect(x: -10_000, y: -10_000, width: 720, height: 400),
            styleMask: [.titled, .resizable, .fullSizeContentView], backing: .buffered, defer: false
        )
        window.isReleasedWhenClosed = false
        window.titlebarAppearsTransparent = transparent
        let style: NSWindow.ToolbarStyle = transparent ? .unifiedCompact : .preference
        window.toolbarStyle = style
        let host = NSHostingController(rootView: browser(1))
        window.contentViewController = host
        defer { window.close() }
        let content = try #require(window.contentView)

        func layout() {
            window.layoutIfNeeded()
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
            content.layoutSubtreeIfNeeded()
        }

        func backdrops() -> [NSVisualEffectView] {
            content.descendants(of: NSVisualEffectView.self).filter {
                $0.material == .headerView && $0.blendingMode == .withinWindow && !$0.isHiddenOrHasHiddenAncestor
            }
        }

        layout()
        #expect(window.toolbarStyle == (transparent ? .unifiedCompact : .unified))
        #expect(window.title == "General")
        #expect(window.subtitle == "Status")
        let scroll = try #require(content.descendants(of: NSScrollView.self).first {
            ($0.documentView?.bounds.height ?? 0) > $0.bounds.height
        })
        let top = scroll.contentView.bounds.origin
        #expect(scroll.contentInsets.top > 0)
        #expect(backdrops().isEmpty)

        scroll.contentView.scroll(to: NSPoint(x: top.x, y: top.y + 100))
        layout()
        if transparent {
            let backdrop = try #require(backdrops().first)
            #expect(backdrop.bounds.height == scroll.contentInsets.top)
            let insets = scroll.contentInsets
            #expect(backdrop.bounds.width == scroll.bounds.width - insets.left - insets.right)
        } else {
            #expect(backdrops().isEmpty)
        }
        #expect(window.titlebarAppearsTransparent == transparent)

        scroll.contentView.scroll(to: top)
        layout()
        #expect(backdrops().isEmpty)

        // A static pane must not inherit the previous pane's scroll position.
        scroll.contentView.scroll(to: NSPoint(x: top.x, y: top.y + 100))
        layout()
        host.rootView = browser(2)
        layout()
        #expect(window.title == "About")
        #expect(window.subtitle.isEmpty)
        #expect(backdrops().isEmpty)

        window.contentViewController = nil
        #expect(window.toolbarStyle == style)
    }
}

private extension NSView {
    func descendants<V: NSView>(of type: V.Type) -> [V] {
        subviews.compactMap { $0 as? V } + subviews.flatMap { $0.descendants(of: type) }
    }
}
#endif
