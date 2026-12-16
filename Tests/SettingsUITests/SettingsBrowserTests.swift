@testable import SettingsUI
import Testing

struct SettingsBrowserTests {
    @Test func filterByGroupTitlePaneOrKeyword() {
        let group = SettingsPaneGroup("Launcher", panes: [
            SettingsPane("Applications", systemImage: "square.grid.2x2", color: .blue, id: 1),
            SettingsPane("Commands", systemImage: "terminal", color: .black, id: 2, keywords: ["Résumé"])
        ])
        #expect(group.matching("  ")?.panes.count == 2)
        #expect(group.matching("launch")?.panes.count == 2)
        #expect(group.matching(" APP ")?.panes.map(\.id) == [1])
        #expect(group.matching("resume")?.panes.map(\.id) == [2])
        #expect(group.matching("missing") == nil)
    }

    @Test func navigationHistory() {
        var history = PaneHistory(current: 1)
        #expect(history.goBack() == nil)
        history.visit(2)
        history.visit(3)
        #expect(history.goBack() == 2)
        history.visit(2)
        #expect(history.goForward() == 3)
        #expect(history.goBack() == 2)
        history.visit(4)
        #expect(history.goForward() == nil)
        history.prune(to: [1, 4])
        #expect(history.goBack() == 1)
    }
}
