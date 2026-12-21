# Swift Settings UI

Native SwiftUI settings for iPhone, iPad, and Mac. Requires Swift 6 and iOS 18+ or macOS 15+.

For forms outside settings, use [Swift Forms UI](https://github.com/gabriel/swift-forms-ui) directly. SettingsUI keeps the existing names as aliases for `GroupedForm`, `FormRow`, `FormToggle`, `FormPicker`, and `FormShortcut`. Existing settings views only need `import SettingsUI` alongside SwiftUI.

## iPhone and iPad

<img src="docs/settings-ios.png" alt="Searchable settings list on iPhone" width="270"> <img src="docs/settings-ios-general.png" alt="General settings on iPhone with a picker, switches, and a button" width="270">

Present `SettingsBrowser` as the root of a sheet or window. It supplies its own navigation. On a compact screen it opens the list first. Tapping a pane pushes its settings, and Back returns to the list while preserving the host’s selected ID. Changing that ID opens the new pane.

On a wide iPad, the list and selected pane appear side by side. `SettingsForm` uses a native grouped form on both devices. For a single settings page, put the form in your own `NavigationStack`.

<img src="docs/settings-ipad.png" alt="General settings beside the settings sidebar on iPad" width="420">

## macOS

<img src="docs/settings-browser.png" alt="General settings in a dark macOS window with sidebar search, grouped icons, navigation buttons, and appearance controls" width="840">

- `SettingsBrowser` adds search, grouped panes with colored icons, and back and forward navigation.
- `SettingsSplitView` combines a persistent system sidebar with a detail pane. The app supplies the selection binding, sidebar items, and detail content.
- `SettingsSidebarRow` provides a native label and symbol with a stable selection value. Standard SwiftUI `Section` and `ForEach` work in the sidebar.
- `SettingsForm` groups native controls in a scroll view. Sections have bold headings, smaller footers, and a subtle inset hairline between adjacent rows. Rows are at least 42 points tall, with at least 9 points of padding above and below their content. The form also works in a single-pane Settings window and inherits the host’s control size.
- `SettingsPicker` aligns a native popup with its row label.

The host app owns its `Settings` scene, window styling, preference persistence, and navigation links. On macOS, the split view uses system backgrounds and a 184-point sidebar that resizes from 166 to 240 points. Sidebar rows align symbols in a 20-point column with a 9-point gap before the title and 3 points of vertical padding on each side. Build the host app with the macOS 26 SDK or later to adopt the system Liquid Glass sidebar on supported macOS versions. The split view’s optional background colors and sidebar width let the host override those defaults.

## Searchable settings browser

The same browser works on all three devices. Supply a unique ID for each pane and keep the selected ID in your app. Search matches group names, pane titles, and optional keywords. Filtering keeps the current pane open. On macOS, Back and Forward (⌘[ and ⌘]) also track changes from deep links.

```swift
struct SearchablePreferences: View {
    enum Pane { case general, shortcuts }
    @State private var pane = Pane.general
    @AppStorage("showsHints") private var showsHints = true

    var body: some View {
        SettingsBrowser(selection: $pane, groups: [
            SettingsPaneGroup("Application", panes: [
                SettingsPane("General", systemImage: "switch.2", color: .gray,
                             id: .general, keywords: ["Hints"]),
                SettingsPane("Shortcuts", systemImage: "keyboard", color: .blue,
                             id: .shortcuts)
            ])
        ]) { selected in
            SettingsForm {
                switch selected {
                case .general:
                    Section("Interface") {
                        SettingsToggle("Show shortcut hints",
                                       subtitle: "Display keyboard shortcuts next to commands.",
                                       isOn: $showsHints)
                    }
                case .shortcuts:
                    Section("Global Shortcuts") {
                        SettingsRow("Show Launcher") {
                            SettingsShortcut(["⌃", "Space"], accessibilityLabel: "Control Space")
                        }
                    }
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 700, minHeight: 420)
        #endif
    }
}
```

`SettingsRow`, `SettingsToggle`, and `SettingsPicker` accept an optional `subtitle:` for supporting text. Use `SettingsRow` with a trailing button for an action. `SettingsShortcut` displays keys read-only. The host handles shortcut registration and editing.

To use colored icons in an existing `SettingsSplitView`, pass `color:` before `value:` in `SettingsSidebarRow`. Omit it to keep the system symbol style.

## More example panes

### Clipboard

`SettingsRow` can pair a label with a storage value, a slider, or a button. Here the privacy controls explain which items stay out of history.

<img src="docs/settings-clipboard.png" alt="Clipboard settings in a dark macOS window with history retention, an image size slider, and privacy controls" width="840">

### Shortcuts

Group shortcuts by where they work. Each `SettingsShortcut` displays individual keycaps and provides a spoken label for VoiceOver.

<img src="docs/settings-shortcuts.png" alt="Shortcuts settings in a dark macOS window with global shortcuts, navigation keys, and a switch for shortcut hints" width="840">

## Install with Swift Package Manager

Add the following package dependency to your manifest or enter its URL in Xcode’s **Add Package Dependencies** dialog.

```swift
.package(url: "https://github.com/gabriel/swift-settings-ui.git", from: "0.1.6")
```

Add the product to your application target.

```swift
.product(name: "SettingsUI", package: "swift-settings-ui")
```

## Use in a macOS Settings scene

```swift
import SettingsUI
import SwiftUI

struct PreferencesView: View {
    private enum Pane: Hashable { case general, advanced }

    @State private var pane: Pane? = .general
    @AppStorage("showsMenuBar") private var showsMenuBar = true
    @AppStorage("appearance") private var appearance = "system"
    @AppStorage("showsDiagnostics") private var showsDiagnostics = false

    var body: some View {
        SettingsSplitView(selection: $pane) {
            SettingsSidebarRow("General", systemImage: "gearshape", value: Pane.general)
            SettingsSidebarRow("Advanced", systemImage: "slider.horizontal.3", value: Pane.advanced)
        } detail: {
            switch pane ?? .general {
            case .general:
                SettingsForm {
                    Section("Interface") {
                        SettingsPicker("Appearance", selection: $appearance) {
                            Text("System").tag("system")
                            Text("Light").tag("light")
                            Text("Dark").tag("dark")
                        }
                        Toggle("Show in Menu Bar", isOn: $showsMenuBar)
                    }
                }
            case .advanced:
                SettingsForm {
                    Section {
                        Toggle("Show Diagnostics", isOn: $showsDiagnostics)
                    }
                }
            }
        }
        .frame(minWidth: 680, minHeight: 440)
    }
}
```

Present `PreferencesView()` inside the app’s existing SwiftUI `Settings` scene.

## Snapshot tests

The Mac mini CI workflow compares the Settings sidebar and form reference images
using Xcode 26.6 when installed, otherwise the runner’s selected Xcode.
To refresh the references, run
`SNAPSHOT_TESTING_RECORD=all swift test` with that toolchain, review the PNG
changes, then run `SNAPSHOT_TESTING_RECORD=never swift test` to compare them.

## License

Swift Settings UI was extracted from [Fritz](https://github.com/gabriel/fritz), its first consumer. It retains Fritz’s [GNU Affero General Public License v3.0](LICENSE).
