import SettingsUI
import SwiftUI
import SwiftUISnapshotTesting
import Testing

@MainActor
struct SettingsSnapshotTests {
    private enum Pane: Hashable {
        case general, advanced
    }

    @Test
    func nativeSidebarAndDetail() {
        // Offscreen AppKit snapshots do not composite the native selection material.
        let selection: Binding<Pane?> = .constant(nil)
        let view = SettingsSplitView(selection: selection) {
            SettingsSidebarRow("General", systemImage: "gearshape", value: Pane.general)
            SettingsSidebarRow("Advanced", systemImage: "slider.horizontal.3", value: Pane.advanced)
        } detail: {
            SettingsForm {
                Section("Interface") {
                    Toggle("Show in Menu Bar", isOn: .constant(true))
                    Toggle("Start at Login", isOn: .constant(false))
                }
            }
            .background(Color(nsColor: .windowBackgroundColor))
        }
        assertSnapshot(view: view, device: .macOS(width: 720, height: 480))
    }

    @Test
    func groupedFormWithPickerAndFooter() {
        let view = SettingsForm {
            Section {
                SettingsPicker("Appearance", selection: .constant("system")) {
                    Text("System").tag("system")
                    Text("Light").tag("light")
                    Text("Dark").tag("dark")
                }
                Toggle("Show in Menu Bar", isOn: .constant(true))
            } header: {
                Text("Interface")
            } footer: {
                Text("These preferences apply immediately.")
            }

            Section("Updates") {
                LabeledContent("Channel", value: "Stable")
            }
        }
        .background(Color(nsColor: .windowBackgroundColor))
        assertSnapshot(view: view, device: .macOS(width: 500, height: 280))
    }

    @Test
    func searchableSidebarAndDescriptiveRows() {
        // Like the native sidebar fixture, avoid offscreen selection material.
        let selection: Binding<Pane?> = .constant(nil)
        let view = SettingsSplitView(selection: selection, sidebarWidth: (180, 230, 320)) {
            Section("Application") {
                SettingsSidebarRow("General", systemImage: "switch.2", color: .gray, value: Pane.general)
                SettingsSidebarRow("Advanced", systemImage: "bolt.fill", color: .orange, value: Pane.advanced)
            }
        } detail: {
            SettingsForm {
                Section("Global Shortcuts") {
                    SettingsRow("Show Launcher") {
                        SettingsShortcut(["⌃", "Space"], accessibilityLabel: "Control Space")
                    }
                }

                Section("General") {
                    SettingsToggle("Launch at login", isOn: .constant(false))
                    SettingsToggle(
                        "Show in menu bar", subtitle: "Shortcuts still work when the icon is hidden.",
                        isOn: .constant(true)
                    )
                    SettingsPicker("Return to search", subtitle: "After the launcher closes.", selection: .constant(0)) {
                        Text("Immediately").tag(0)
                        Text("Never").tag(1)
                    }
                    SettingsRow("Welcome guide", subtitle: "Review the steps from first launch.") {
                        Button("Show Again") {}
                    }
                }
            }
            .background(Color(nsColor: .windowBackgroundColor))
        }
        .searchable(text: .constant(""), placement: .sidebar)
        assertSnapshot(view: view, device: .macOS(width: 800, height: 440))
    }
}
