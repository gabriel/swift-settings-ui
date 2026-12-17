import SwiftUI

/// Settings groups with native controls and subtle group fills.
public struct SettingsForm<Content: View>: View {
    @Environment(\.pixelLength) private var pixelLength
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        #if os(iOS)
        Form { content }
            .formStyle(.grouped)
        #else
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                ForEach(sections: content) { section in
                    if !section.content.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            sectionHeader(section)
                            sectionRows(section)
                            sectionFooter(section)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .contentMargins(.trailing, -3, for: .scrollIndicators)
        .labeledContentStyle(SettingsLabeledContentStyle())
        .toggleStyle(.switch)
        .buttonStyle(.bordered)
        #endif
    }

    #if os(macOS)
    private func sectionHeader(_ section: SectionConfiguration) -> some View {
        ForEach(section.header) { header in
            header.font(.body.weight(.bold))
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, 10)
        }
    }

    private func sectionRows(_ section: SectionConfiguration) -> some View {
        let firstRowID = section.content.first?.id
        return VStack(spacing: 0) {
            ForEach(section.content) { row in
                if row.id != firstRowID {
                    Rectangle()
                        .fill(.primary.opacity(0.10))
                        .frame(height: pixelLength)
                        .accessibilityHidden(true)
                }
                row
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 9)
                    .frame(minHeight: 42)
            }
        }
        .padding(.horizontal, 10)
        .background(.primary.opacity(0.025), in: .rect(cornerRadius: 8))
    }

    private func sectionFooter(_ section: SectionConfiguration) -> some View {
        ForEach(section.footer) { footer in
            footer.font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 10)
        }
    }
    #endif
}

/// A two-line label paired with a trailing value, control, or action.
public struct SettingsRow<Content: View>: View {
    private let title: LocalizedStringKey
    private let subtitle: LocalizedStringKey?
    private let content: Content

    public init(
        _ title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    public var body: some View {
        LabeledContent {
            content
        } label: {
            SettingsLabel(title: title, subtitle: subtitle)
        }
    }
}

private struct SettingsLabel: View {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// A switch with optional supporting text.
public struct SettingsToggle: View {
    private let title: LocalizedStringKey
    private let subtitle: LocalizedStringKey?
    @Binding private var isOn: Bool

    public init(_ title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil, isOn: Binding<Bool>) {
        self.title = title
        self.subtitle = subtitle
        _isOn = isOn
    }

    public var body: some View {
        #if os(iOS)
        Toggle(isOn: $isOn) { SettingsLabel(title: title, subtitle: subtitle) }
        #else
        SettingsRow(title, subtitle: subtitle) {
            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
        }
        #endif
    }
}

/// Read-only shortcut display. Supply spoken names for symbolic keys.
public struct SettingsShortcut: View {
    private let keys: [String]
    private let accessibilityLabel: LocalizedStringKey

    public init(_ keys: [String], accessibilityLabel: LocalizedStringKey) {
        self.keys = keys
        self.accessibilityLabel = accessibilityLabel
    }

    public var body: some View {
        HStack(spacing: 4) {
            ForEach(keys.indices, id: \.self) { index in
                Text(verbatim: keys[index])
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 4)
                    .frame(minWidth: 17, minHeight: 17)
                    .background(.primary.opacity(0.09), in: .rect(cornerRadius: 4))
            }
        }
        .foregroundStyle(.secondary)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(accessibilityLabel))
    }
}

public struct SettingsPicker<Selection: Hashable, Content: View>: View {
    private let title: LocalizedStringKey
    private let subtitle: LocalizedStringKey?
    private let selection: Binding<Selection>
    private let content: Content

    public init(
        _ title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil,
        selection: Binding<Selection>, @ViewBuilder content: () -> Content
    ) {
        self.subtitle = subtitle
        self.title = title
        self.selection = selection
        self.content = content()
    }

    public var body: some View {
        #if os(iOS)
        Picker(selection: selection) {
            content
        } label: {
            SettingsLabel(title: title, subtitle: subtitle)
        }
        .pickerStyle(.menu)
        #else
        SettingsRow(title, subtitle: subtitle) {
            Picker(title, selection: selection) { content }
                .labelsHidden()
                .pickerStyle(.menu)
                .buttonStyle(.borderless)
        }
        #endif
    }
}

private struct SettingsLabeledContentStyle: LabeledContentStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            configuration.label
                .frame(maxWidth: .infinity, alignment: .leading)
            configuration.content
                .multilineTextAlignment(.trailing)
        }
    }
}
