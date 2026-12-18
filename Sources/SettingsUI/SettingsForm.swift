import FormsUI
import SwiftUI

/// The grouped form layout shared with FormsUI.
public typealias SettingsForm<Content: View> = GroupedForm<Content>

/// A two-line label paired with a trailing value, control, or action.
public typealias SettingsRow<Content: View> = FormRow<Content>

/// A switch with optional supporting text.
public typealias SettingsToggle = FormToggle

/// Read-only shortcut display. Supply spoken names for symbolic keys.
public typealias SettingsShortcut = FormShortcut

/// A menu picker with optional supporting text.
public typealias SettingsPicker<Selection: Hashable, Content: View> = FormPicker<Selection, Content>
