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
        self.sidebarWidth = sidebarWidth
        self.sidebarBackground = sidebarBackground
        self.detailBackground = detailBackground
        self.sidebar = sidebar()
        self.detail = detail()
    }

    public var body: some View {
        NavigationSplitView(columnVisibility: .constant(.all)) {
            if let sidebarWidth {
                sidebarList.navigationSplitViewColumnWidth(
                    min: sidebarWidth.min, ideal: sidebarWidth.ideal, max: sidebarWidth.max
                )
            } else {
                sidebarList
            }
        } detail: {
            detail.background {
                if let detailBackground {
                    detailBackground.ignoresSafeArea(.container, edges: .top)
                }
            }
        }
    }

    @ViewBuilder
    private var sidebarList: some View {
        let list = List(selection: $selection) {
            sidebar
        }
        .listStyle(.sidebar)
        .toolbar(removing: .sidebarToggle)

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
        Label {
            title
        } icon: {
            if let color {
                Image(systemName: systemImage)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 20, height: 20)
                    .background(color.gradient, in: .rect(cornerRadius: 5))
            } else {
                Image(systemName: systemImage)
            }
        }
        .tag(value)
    }
}
