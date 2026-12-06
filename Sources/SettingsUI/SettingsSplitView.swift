import SwiftUI

/// A persistent Settings sidebar with caller-owned selection and an edge-to-edge detail.
public struct SettingsSplitView<Selection: Hashable, Sidebar: View, Detail: View>: View {
    @Binding private var selection: Selection?
    private let sidebarWidth: (min: CGFloat, ideal: CGFloat, max: CGFloat)
    private let sidebarBackground: Color
    private let detailBackground: Color
    private let sidebar: Sidebar
    private let detail: Detail

    public init(
        selection: Binding<Selection?>,
        sidebarWidth: (min: CGFloat, ideal: CGFloat, max: CGFloat) = (180, 190, 245),
        sidebarBackground: Color = Color(nsColor: .windowBackgroundColor),
        detailBackground: Color = Color(nsColor: .windowBackgroundColor),
        @ViewBuilder sidebar: () -> Sidebar,
        @ViewBuilder detail: () -> Detail
    ) {
        _selection = selection
        self.sidebarWidth = sidebarWidth
        self.sidebarBackground = sidebarBackground
        self.detailBackground = detailBackground
        self.sidebar = sidebar()
        self.detail = detail()
    }

    public var body: some View {
        GeometryReader { geometry in
            NavigationSplitView(columnVisibility: .constant(.all)) {
                List(selection: $selection) {
                    sidebar
                }
                .listStyle(.sidebar)
                .controlSize(.small)
                .environment(\.defaultMinListRowHeight, 26)
                .scrollContentBackground(.hidden)
                .background(sidebarBackground)
                .navigationSplitViewColumnWidth(min: sidebarWidth.min, ideal: sidebarWidth.ideal, max: sidebarWidth.max)
                .toolbar(removing: .sidebarToggle)
            } detail: {
                detail
                    .frame(maxWidth: .infinity)
                    .frame(height: geometry.size.height, alignment: .top)
                    .background {
                        detailBackground.ignoresSafeArea(.container, edges: .top)
                    }
            }
            .navigationSplitViewStyle(.prominentDetail)
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }
}

/// A compact labeled choice for the sidebar in `SettingsSplitView`.
public struct SettingsSidebarRow<Value: Hashable>: View {
    private let title: LocalizedStringKey
    private let systemImage: String
    private let value: Value

    public init(_ title: LocalizedStringKey, systemImage: String, value: Value) {
        self.title = title
        self.systemImage = systemImage
        self.value = value
    }

    public var body: some View {
        Label(title, systemImage: systemImage)
            .listRowInsets(EdgeInsets(top: 2, leading: 8, bottom: 2, trailing: 8))
            .tag(value)
    }
}
