import SwiftUI

/// A destination in a settings browser. IDs must be unique across all groups.
public struct SettingsPane<ID: Hashable>: Identifiable {
    public let id: ID
    let title: LocalizedStringResource
    let systemImage: String
    let color: Color
    let keywords: [LocalizedStringResource]

    public init(
        _ title: LocalizedStringResource, systemImage: String, color: Color,
        id: ID, keywords: [LocalizedStringResource] = []
    ) {
        self.title = title
        self.systemImage = systemImage
        self.color = color
        self.id = id
        self.keywords = keywords
    }
}

public struct SettingsPaneGroup<ID: Hashable> {
    let title: LocalizedStringResource
    let panes: [SettingsPane<ID>]

    public init(_ title: LocalizedStringResource, panes: [SettingsPane<ID>]) {
        self.title = title
        self.panes = panes
    }

    func matching(_ query: String) -> Self? {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let matches = panes.filter { pane in
            term.isEmpty || ([title, pane.title] + pane.keywords).contains {
                String(localized: $0).localizedStandardContains(term)
            }
        }
        return matches.isEmpty ? nil : Self(title, panes: matches)
    }
}

/// A searchable settings list with adaptive navigation and macOS pane history.
/// Keep the selection in the host so deep links participate in navigation.
public struct SettingsBrowser<ID: Hashable, Detail: View>: View {
    @Binding private var selection: ID
    private let groups: [SettingsPaneGroup<ID>]
    private let detail: (ID) -> Detail
    @State private var query = ""
    #if os(macOS)
    @State private var history: PaneHistory<ID>
    #else
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var showsDetail = false
    #endif

    public init(
        selection: Binding<ID>, groups: [SettingsPaneGroup<ID>],
        @ViewBuilder detail: @escaping (ID) -> Detail
    ) {
        _selection = selection
        self.groups = groups
        self.detail = detail
        #if os(macOS)
        _history = State(initialValue: PaneHistory(current: selection.wrappedValue))
        #endif
    }

    public var body: some View {
        let panes = groups.flatMap(\.panes)
        let results = groups.compactMap { $0.matching(query) }
        SettingsSplitView(selection: listSelection, sidebarWidth: (180, 230, 320)) {
            ForEach(results.indices, id: \.self) { index in
                let group = results[index]
                Section {
                    ForEach(group.panes) { pane in
                        SettingsSidebarRow(
                            title: Text(pane.title),
                            systemImage: pane.systemImage, color: pane.color, value: pane.id
                        )
                    }
                } header: {
                    Text(group.title)
                }
            }
            if results.isEmpty {
                Text("No matching settings").foregroundStyle(.secondary)
            }
        } detail: {
            detail(selection)
                .id(selection)
                .navigationTitle(panes.first { $0.id == selection }.map { Text($0.title) } ?? Text("Settings"))
                #if os(macOS)
                .toolbar {
                    ToolbarItemGroup(placement: .navigation) {
                        Button("Back", systemImage: "chevron.left") {
                            if let id = history.goBack() { selection = id }
                        }
                        .disabled(history.back.isEmpty)
                        .keyboardShortcut("[")
                        Button("Forward", systemImage: "chevron.right") {
                            if let id = history.goForward() { selection = id }
                        }
                        .disabled(history.forward.isEmpty)
                        .keyboardShortcut("]")
                    }
                }
                #endif
        }
        #if os(macOS)
        .searchable(text: $query, placement: .sidebar)
        .onChange(of: selection) { _, id in
            history.visit(id)
            history.prune(to: Set(panes.map(\.id)))
        }
        .onChange(of: panes.map(\.id)) { _, ids in
            history.prune(to: Set(ids))
        }
        #else
        .searchable(text: $query, placement: sizeClass == .compact ? .sidebar : .automatic)
        .onChange(of: selection) { showsDetail = true }
        #endif
    }

    // Compact navigation can pop to the list without clearing the host's pane.
    private var listSelection: Binding<ID?> {
        Binding(
            get: {
                #if os(iOS)
                if sizeClass == .compact && !showsDetail { return nil }
                #endif
                return selection
            },
            set: { id in
                #if os(iOS)
                showsDetail = id != nil
                #endif
                if let id { selection = id }
            }
        )
    }
}

struct PaneHistory<ID: Hashable> {
    private(set) var current: ID
    private(set) var back: [ID] = []
    private(set) var forward: [ID] = []

    mutating func visit(_ id: ID) {
        guard id != current else { return }
        back.append(current)
        current = id
        forward.removeAll()
    }

    mutating func goBack() -> ID? {
        guard let id = back.popLast() else { return nil }
        forward.append(current)
        current = id
        return id
    }

    mutating func goForward() -> ID? {
        guard let id = forward.popLast() else { return nil }
        back.append(current)
        current = id
        return id
    }

    mutating func prune(to ids: Set<ID>) {
        back.removeAll { !ids.contains($0) }
        forward.removeAll { !ids.contains($0) }
    }
}
