import Foundation
import LedgeCore

/// Everything the user can change, stored as one JSON blob in UserDefaults.
struct Settings: Codable, Equatable {
    var version = Settings.currentVersion
    var enabled = true
    var sliderLayout: SliderLayout = .sides
    var leftAction: EdgeAction = .brightness
    var rightAction: EdgeAction = .volume
    /// Top-center horizontal slider (between top-left and top-right tap corners).
    var topAction: EdgeAction = .keyboardBacklight
    var activeArea: ActiveArea = .full
    var requireModifier = false
    var ignoreWhileTyping = true
    var controlCenterSwipe = false
    var tapActions: [TapZone: TapAction] = [.topRight: .mute]
    var mediaStrip = true
    var reverseMediaSwipe = false
    var haptics: HapticStrength = .medium
    var sensitivity = 1.5
    var edgeWidth = 0.07
    var stepSize: StepSize = .smooth
    var freezePointer = true
    var blockScrolling = true
    var fineControl = true
    var hudStyle: HUDStyle = .system
    var hudColorMode: HUDColorMode = .colorful
    var showPasteToast = true
    var showTapPulse = true
    /// Bundle IDs of apps where edge gestures auto-pause while frontmost.
    var pausedAppBundleIDs: [String] = []
    var appearance: AppearanceMode = .auto
    var hasSeenSetup = false

    static let currentVersion = 5

    init() {}

    // Decode field by field so settings saved by an older build keep working.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = Settings()
        func value<T: Decodable>(_ key: CodingKeys, _ fallback: T) -> T {
            (try? c.decode(T.self, forKey: key)) ?? fallback
        }
        version = value(.version, 1)
        enabled = value(.enabled, d.enabled)
        sliderLayout = .sides
        leftAction = value(.leftAction, d.leftAction)
        rightAction = value(.rightAction, d.rightAction)
        topAction = value(.topAction, d.topAction)
        activeArea = value(.activeArea, d.activeArea)
        requireModifier = value(.requireModifier, d.requireModifier)
        ignoreWhileTyping = value(.ignoreWhileTyping, d.ignoreWhileTyping)
        controlCenterSwipe = false
        tapActions = value(.tapActions, d.tapActions)
        mediaStrip = value(.mediaStrip, d.mediaStrip)
        reverseMediaSwipe = value(.reverseMediaSwipe, d.reverseMediaSwipe)
        haptics = value(.haptics, d.haptics)
        sensitivity = value(.sensitivity, d.sensitivity)
        edgeWidth = value(.edgeWidth, d.edgeWidth)
        stepSize = value(.stepSize, d.stepSize)
        freezePointer = value(.freezePointer, d.freezePointer)
        blockScrolling = value(.blockScrolling, d.blockScrolling)
        fineControl = value(.fineControl, d.fineControl)
        hudStyle = value(.hudStyle, d.hudStyle)
        hudColorMode = value(.hudColorMode, d.hudColorMode)
        showPasteToast = value(.showPasteToast, d.showPasteToast)
        showTapPulse = value(.showTapPulse, d.showTapPulse)
        pausedAppBundleIDs = value(.pausedAppBundleIDs, d.pausedAppBundleIDs)
        appearance = value(.appearance, d.appearance)
        hasSeenSetup = value(.hasSeenSetup, d.hasSeenSetup)

        if version < 2 {
            if edgeWidth == 0.05 { edgeWidth = d.edgeWidth }
        }
        version = Settings.currentVersion
    }

    func action(for edge: Side) -> EdgeAction {
        switch edge {
        case .left: return leftAction
        case .right: return rightAction
        case .top: return topAction
        }
    }

    /// Assigns `newAction` to `edge`. If another edge already uses `newAction`, swaps the two
    /// so Display Brightness, Volume, and Keyboard Brightness stay cleanly interconnected.
    mutating func setAction(_ newAction: EdgeAction, for edge: Side) {
        let previous = action(for: edge)
        guard previous != newAction else { return }
        if newAction != .off, let other = Side.allCases.first(where: { $0 != edge && action(for: $0) == newAction }) {
            assign(previous, to: other)
        }
        assign(newAction, to: edge)
    }

    private mutating func assign(_ newAction: EdgeAction, to edge: Side) {
        switch edge {
        case .left: leftAction = newAction
        case .right: rightAction = newAction
        case .top: topAction = newAction
        }
    }

    var gestureConfig: GestureConfig {
        var config = GestureConfig()
        config.layout = .sides
        config.edgeWidth = edgeWidth
        config.activeArea = activeArea
        config.leftEdge = leftAction != .off
        config.rightEdge = rightAction != .off
        config.topKeyboardEdge = topAction != .off
        config.mediaStrip = mediaStrip
        config.tapZones = Set(tapActions.filter { zone, action in
            action != .none && !(zone == .topCenter && topAction != .off)
        }.keys)
        config.ignoreWhileTyping = ignoreWhileTyping
        config.pullDown = false
        return config
    }

    func tapAction(for zone: TapZone) -> TapAction {
        if zone == .topCenter && topAction != .off { return .none }
        return tapActions[zone] ?? .none
    }
}

final class Preferences: ObservableObject {
    static let shared = Preferences()

    private static let key = "settings.v1"

    @Published var settings: Settings {
        didSet {
            guard settings != oldValue, let data = try? JSONEncoder().encode(settings) else { return }
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }

    private init() {
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let decoded = try? JSONDecoder().decode(Settings.self, from: data) {
            settings = decoded
        } else {
            settings = Settings()
        }
    }
}
