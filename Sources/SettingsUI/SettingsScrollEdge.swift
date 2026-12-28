#if os(macOS)
import AppKit
import SwiftUI

/// Prefer the system scroll edge and keep the fallback local to the detail column.
struct SettingsScrollEdge<Selection: Hashable>: ViewModifier {
    let selection: Selection?
    @State private var position = Position.top

    // A pane with no scroll view won't send a geometry update when selected.
    private enum Position: Equatable {
        case top
        case underToolbar(Selection?)
    }

    func body(content: Content) -> some View {
        detail(content)
            .onScrollGeometryChange(for: Position.self) { geometry in
                let inset = geometry.contentInsets.top
                return inset > 0 && geometry.contentOffset.y > -inset ? .underToolbar(selection) : .top
            } action: { _, newPosition in
                position = newPosition
            }
            .overlay {
                if position == .underToolbar(selection) {
                    GeometryReader { proxy in
                        let height = proxy.safeAreaInsets.top
                        if height > 0 {
                            TransparentTitlebarBackdrop()
                                .frame(height: height)
                                .offset(y: -height)
                        }
                    }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                }
            }
    }

    @ViewBuilder
    private func detail(_ content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(macOS 26, *) {
            content.scrollEdgeEffectStyle(.soft, for: .top)
        } else {
            content
        }
        #else
        content
        #endif
    }
}

/// AppKit omits the native backdrop when a host opts into a transparent title bar.
private struct TransparentTitlebarBackdrop: NSViewRepresentable {
    func makeNSView(context: Context) -> Host { Host() }
    func updateNSView(_ view: Host, context: Context) {}

    final class Host: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            subviews.removeAll()
            guard window?.titlebarAppearsTransparent == true else { return }

            let backdrop = NSVisualEffectView(frame: bounds)
            backdrop.blendingMode = .withinWindow
            backdrop.material = .headerView
            backdrop.autoresizingMask = [.width, .height]
            addSubview(backdrop)

            let separator = NSBox(frame: NSRect(x: 0, y: 0, width: bounds.width, height: 1))
            separator.boxType = .separator
            separator.autoresizingMask = [.width, .maxYMargin]
            addSubview(separator)
        }
    }
}
#endif
