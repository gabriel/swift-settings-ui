import SwiftUI

/// A native Settings sidebar with caller-owned selection and optional appearance overrides.
public struct SettingsSplitView<Selection: Hashable, Sidebar: View, Detail: View>: View {
    @Binding private var selection: Selection?
    private let sidebarWidth: (min: CGFloat, ideal: CGFloat, max: CGFloat)?
    private let sidebarBackground: Color?
    private let detailBackground: Color?
    private let sidebar: Sidebar
    private let detail: Detail

    public init(
        selection: Binding<Selection?>,
        sidebarWidth: (min: CGFloat, ideal: CGFloat, max: CGFloat)? = nil,
        sidebarBackground: Color? = nil,
        detailBackground: Color? = nil,
        @ViewBuilder sidebar: () -> Sidebar,
        @ViewBuilder detail: () -> Detail
    ) {
        _selection = selection
        #if os(macOS)
        self.sidebarWidth = sidebarWidth ?? (min: 166, ideal: 184, max: 240)
        #else
        self.sidebarWidth = sidebarWidth
        #endif
        self.sidebarBackground = sidebarBackground
        self.detailBackground = detailBackground
        self.sidebar = sidebar()
        self.detail = detail()
    }

    public var body: some View {
        #if os(iOS)
        NavigationSplitView {
            sidebarColumn.navigationTitle("Settings")
        } detail: {
            detailColumn
        }
        #else
        NavigationSplitView(columnVisibility: .constant(.all)) {
            sidebarColumn
        } detail: {
            detailColumn
                .modifier(SettingsScrollEdge(selection: selection))
        }
        #endif
    }

    @ViewBuilder
    private var sidebarColumn: some View {
        if let sidebarWidth {
            sidebarList.navigationSplitViewColumnWidth(
                min: sidebarWidth.min, ideal: sidebarWidth.ideal, max: sidebarWidth.max
            )
        } else {
            sidebarList
        }
    }

    private var detailColumn: some View {
        detail.background {
            if let detailBackground {
                detailBackground.ignoresSafeArea(.container, edges: .top)
            }
        }
    }

    @ViewBuilder
    private var sidebarList: some View {
        let list = List(selection: $selection) {
            sidebar
        }
        #if os(macOS)
        .listStyle(.sidebar)
        .toolbar(removing: .sidebarToggle)
        #endif

        if let sidebarBackground {
            list
                .scrollContentBackground(.hidden)
                .background(sidebarBackground)
        } else {
            list
        }
    }
}

/// A labeled choice for the sidebar in `SettingsSplitView`.
public struct SettingsSidebarRow<Value: Hashable>: View {
    private let title: Text
    private let color: Color?
    private let systemImage: String
    private let value: Value

    public init(_ title: LocalizedStringKey, systemImage: String, color: Color? = nil, value: Value) {
        self.init(title: Text(title), systemImage: systemImage, color: color, value: value)
    }

    init(title: Text, systemImage: String, color: Color?, value: Value) {
        self.title = title
        self.color = color
        self.systemImage = systemImage
        self.value = value
    }

    public var body: some View {
        #if os(iOS)
        NavigationLink(value: value) { label }
        #else
        label
            .labelStyle(SettingsSidebarLabelStyle())
            .tag(value)
        #endif
    }

    private var label: some View {
        Label {
            title
        } icon: {
            if let color {
                Image(systemName: systemImage)
                    .foregroundStyle(.white)
                    #if os(iOS)
                    .font(.system(size: 17, weight: .medium))
                    .frame(width: 30, height: 30)
                    .background(color.gradient, in: .rect(cornerRadius: 7))
                    #else
                    .font(.system(size: 12, weight: .medium))
                    .frame(width: 20, height: 20)
                    .background(color.gradient, in: .rect(cornerRadius: 5))
                    #endif
            } else {
                Image(systemName: systemImage)
            }
        }
    }
}

#if os(macOS)
private struct SettingsSidebarLabelStyle: LabelStyle {
    @Environment(\.backgroundProminence) private var prominence

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 7) {
            configuration.icon
                .foregroundStyle(prominence == .increased ? Color.primary : Color.accentColor)
                .font(.system(size: 14))
                .frame(width: 20, height: 20)
            configuration.title
        }
        .padding(.leading, 3)
        .padding(.vertical, 2)
    }
}
#endif
