import AppKit
import LedgeCore
import ServiceManagement
import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @ObservedObject var prefs: Preferences
    @ObservedObject var model: AppModel
    let actions: AppActions
    let back: () -> Void
    @State private var opensAtLogin = SMAppService.mainApp.status == .enabled

    private var edgeOptions: [EdgeAction] {
        EdgeAction.allCases.filter { $0 != .keyboardBacklight || KeyboardLight.isAvailable }
    }

    private func edgeBinding(_ edge: Side) -> Binding<EdgeAction> {
        Binding(
            get: { prefs.settings.action(for: edge) },
            set: { prefs.settings.setAction($0, for: edge) }
        )
    }

    var body: some View {
        let settings = prefs.settings
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                LedgeMark()
                Text("Settings").font(.system(size: 15, weight: .semibold))
                Spacer()
            }

            ScrollView {
                VStack(spacing: 10) {
                    rows(settings)
                }
                .padding(.horizontal, 16)
            }
            .frame(height: 560)
            .padding(.horizontal, -16)

            Divider().padding(.top, 4)
            HStack {
                Button(action: back) {
                    Label("Back", systemImage: "chevron.left")
                }
                .buttonStyle(.plain)
                Spacer()
                Text("by Siraj  v\(Bundle.main.shortVersion)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .font(.system(size: 13))
        }
        .padding(16)
        .liquidGlassPanel(radius: 22)
    }

    @ViewBuilder
    private func rows(_ settings: Settings) -> some View {
        SectionHeader(title: "Edges (Auto-Swaps)")
        SettingRow(symbol: "rectangle.topthird.inset.filled", title: "Top Center",
                   subtitle: "Between top-left & top-right corners", active: settings.topAction != .off) {
            RowPicker(selection: edgeBinding(.top), options: edgeOptions, title: \.title)
        }
        SettingRow(symbol: "rectangle.lefthalf.inset.filled", title: "Left Edge", active: settings.leftAction != .off) {
            RowPicker(selection: edgeBinding(.left), options: edgeOptions, title: \.title)
        }
        SettingRow(symbol: "rectangle.righthalf.inset.filled", title: "Right Edge", active: settings.rightAction != .off) {
            RowPicker(selection: edgeBinding(.right), options: edgeOptions, title: \.title)
        }
        SettingRow(symbol: "arrow.left.arrow.right", title: "Swap Sides",
                   subtitle: "\(settings.leftAction.title) left · \(settings.rightAction.title) right", active: false) {
            Button("Swap") {
                let left = prefs.settings.leftAction
                prefs.settings.leftAction = prefs.settings.rightAction
                prefs.settings.rightAction = left
            }
            .controlSize(.small)
        }
        SettingRow(symbol: "rectangle.bottomhalf.inset.filled", title: "Active Area",
                   subtitle: "Where side-edge slides may start", active: settings.activeArea != .full) {
            RowPicker(selection: $prefs.settings.activeArea, options: ActiveArea.allCases, title: \.title)
        }
        SettingRow(symbol: "keyboard", title: "Ignore While Typing", subtitle: "No mistouches from resting hands",
                   active: settings.ignoreWhileTyping) {
            Toggle("", isOn: $prefs.settings.ignoreWhileTyping).labelsHidden().toggleStyle(.switch).controlSize(.small)
        }
        SettingRow(symbol: "option", title: "Require Fn or ⌥", subtitle: "Only react while holding a modifier",
                   active: settings.requireModifier) {
            Toggle("", isOn: $prefs.settings.requireModifier).labelsHidden().toggleStyle(.switch).controlSize(.small)
        }
        SettingRow(symbol: "square.grid.3x2.fill", title: "Tap Sections",
                   subtitle: "Double-tap corners & areas (includes Paste)",
                   active: settings.tapActions.contains { $0.value != .none }) {
            Button("Edit…", action: actions.showSections).controlSize(.small)
        }

        SectionHeader(title: "HUD & Feedback")
        SettingRow(symbol: "rectangle.inset.filled", title: "Liquid Glass HUD",
                   subtitle: "340×46 pt · Pure transparent glass", active: settings.hudStyle != .off) {
            RowPicker(selection: $prefs.settings.hudStyle, options: HUDStyle.allCases, title: \.title)
        }
        SettingRow(symbol: "paintpalette.fill", title: "HUD Color",
                   subtitle: settings.hudColorMode == .colorful ? "Orange · Blue · Purple" : "Adaptive monochrome",
                   active: settings.hudStyle != .off) {
            Picker("", selection: $prefs.settings.hudColorMode) {
                ForEach(HUDColorMode.allCases) { Text($0.title).tag($0) }
            }
            .labelsHidden().pickerStyle(.segmented).controlSize(.small).fixedSize()
        }
        SettingRow(symbol: "hand.tap", title: "Tap Confirmation Pulse",
                   subtitle: "Brief glass flash on double-taps", active: settings.showTapPulse) {
            Toggle("", isOn: $prefs.settings.showTapPulse).labelsHidden().toggleStyle(.switch).controlSize(.small)
        }
        SettingRow(symbol: "doc.on.clipboard", title: "Show “Pasted” Flash",
                   subtitle: "Pulse when double-tap Paste fires", active: settings.showPasteToast) {
            Toggle("", isOn: $prefs.settings.showPasteToast).labelsHidden().toggleStyle(.switch).controlSize(.small)
        }

        SectionHeader(title: "Auto-Pause in Apps")
        SettingRow(symbol: "app.badge.checkmark", title: "Excluded Apps",
                   subtitle: settings.pausedAppBundleIDs.isEmpty ? "None added" : "\(settings.pausedAppBundleIDs.count) app(s) auto-paused",
                   active: !settings.pausedAppBundleIDs.isEmpty) {
            Button("Add App…") { addPausedApp() }.controlSize(.small)
        }
        ForEach(settings.pausedAppBundleIDs, id: \.self) { bundleID in
            HStack(spacing: 8) {
                Text(Self.appName(for: bundleID))
                    .font(.system(size: 12))
                    .lineLimit(1)
                Spacer()
                Button {
                    prefs.settings.pausedAppBundleIDs.removeAll { $0 == bundleID }
                } label: {
                    Image(systemName: "minus.circle.fill").foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.leading, 42)
        }

        SectionHeader(title: "While Sliding")
        SettingRow(symbol: "cursorarrow", title: "Freeze Pointer", subtitle: "Pointer stays hidden and still",
                   active: settings.freezePointer) {
            Toggle("", isOn: $prefs.settings.freezePointer).labelsHidden().toggleStyle(.switch).controlSize(.small)
        }
        SettingRow(symbol: "scroll", title: "Stop Page Scrolling", subtitle: "Pages stay put under a slide",
                   active: settings.blockScrolling) {
            Toggle("", isOn: $prefs.settings.blockScrolling).labelsHidden().toggleStyle(.switch).controlSize(.small)
        }
        SettingRow(symbol: "ruler", title: "Steps", subtitle: "Smooth ticks like the keys every 1/16",
                   active: settings.stepSize != .smooth) {
            RowPicker(selection: $prefs.settings.stepSize, options: StepSize.allCases, title: \.title)
        }
        SettingRow(symbol: "dial.medium", title: "Fine Control", subtitle: "Hold ⇧⌥ to slide 4× finer",
                   active: settings.fineControl) {
            Toggle("", isOn: $prefs.settings.fineControl).labelsHidden().toggleStyle(.switch).controlSize(.small)
        }

        SectionHeader(title: "General")
        SettingRow(symbol: "circle.lefthalf.filled", title: "Appearance") {
            Picker("", selection: $prefs.settings.appearance) {
                ForEach(AppearanceMode.allCases) { Text($0.title).tag($0) }
            }
            .labelsHidden().pickerStyle(.segmented).controlSize(.small).fixedSize()
        }
        SettingRow(symbol: "power", title: "Open at Login", active: opensAtLogin) {
            Toggle("", isOn: Binding(get: { opensAtLogin }, set: setOpensAtLogin))
                .labelsHidden().toggleStyle(.switch).controlSize(.small)
        }
        SettingRow(symbol: "hand.raised.fill", title: "Accessibility",
                   subtitle: model.accessibilityGranted ? "Granted" : "Needed for pointer freeze, taps & Cleaning Mode",
                   active: model.accessibilityGranted) {
            if model.accessibilityGranted {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
            } else {
                Button("Grant", action: actions.requestAccessibility).controlSize(.small)
            }
        }
        SettingRow(symbol: "envelope.fill", title: "Contact Us",
                   subtitle: "Reach the developer",
                   active: true) {
            ContactUsMenu()
        }
    }

    private func addPausedApp() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.canChooseDirectories = false
        panel.prompt = "Add"
        panel.begin { response in
            guard response == .OK, let url = panel.url,
                  let id = Bundle(url: url)?.bundleIdentifier,
                  !prefs.settings.pausedAppBundleIDs.contains(id) else { return }
            prefs.settings.pausedAppBundleIDs.append(id)
        }
    }

    private static func appName(for bundleID: String) -> String {
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
            return FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: "")
        }
        return bundleID
    }

    private func setOpensAtLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            NSLog("Ledge Custom: open at login failed: \(error.localizedDescription)")
        }
        opensAtLogin = SMAppService.mainApp.status == .enabled
    }
}

extension Bundle {
    var shortVersion: String {
        infoDictionary?["CFBundleShortVersionString"] as? String ?? "dev"
    }
}

/// Compact "Contact Us" button that opens a clean dropdown with only the Instagram option (URL hidden).
struct ContactUsMenu: View {
    @State private var showPopover = false

    var body: some View {
        Button {
            showPopover.toggle()
        } label: {
            HStack(spacing: 4) {
                Text("Contact")
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .bold))
            }
        }
        .controlSize(.small)
        .popover(isPresented: $showPopover, arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: 0) {
                Button {
                    showPopover = false
                    DeveloperLinks.openInstagram()
                } label: {
                    HStack(spacing: 10) {
                        InstagramIcon(size: 18)
                        Text("Instagram")
                            .font(.system(size: 13, weight: .medium))
                        Spacer(minLength: 8)
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .frame(width: 152)
            .padding(4)
        }
    }
}
