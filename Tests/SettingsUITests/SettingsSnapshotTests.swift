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
}
