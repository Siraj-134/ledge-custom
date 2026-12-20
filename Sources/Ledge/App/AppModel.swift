import AppKit
import LedgeCore

/// Live state shown in the menu: levels, permission, ambient light, devices and fingers.
final class AppModel: ObservableObject {
    static let shared = AppModel()

    enum Status: Equatable {
        case ready, paused, pausedForApp(String), cleaning, needsAccess, noTrackpad

        var title: String {
            switch self {
            case .ready: return "Ready"
            case .paused: return "Paused"
            case .pausedForApp(let name): return "Paused · \(name)"
            case .cleaning: return "Cleaning"
            case .needsAccess: return "Needs Access"
            case .noTrackpad: return "No Trackpad"
            }
        }
    }

    @Published var brightness: Double?
    @Published var volume: Double?
    @Published var muted = false
    @Published var keyboardLight: Double?
    @Published var accessibilityGranted = false
    @Published var pausedForAppName: String?
    @Published var devices: [TrackpadDevice] = []
    @Published var touches: [Touch] = []
    @Published var activeEdge: Side?
    var menuIsOpen = false

    func status(enabled: Bool) -> Status {
        if CleaningModeController.shared.isActive { return .cleaning }
        if !enabled { return .paused }
        if !accessibilityGranted { return .needsAccess }
        if let app = pausedForAppName { return .pausedForApp(app) }
        if devices.isEmpty { return .noTrackpad }
        return .ready
    }

    var primarySurface: SurfaceSize {
        (devices.first(where: \.isBuiltIn) ?? devices.first)?.surface ?? .fallback
    }

    func value(for action: EdgeAction) -> Double? {
        switch action {
        case .brightness: return brightness
        case .volume: return muted ? 0 : volume
        case .keyboardBacklight: return keyboardLight
        case .off: return nil
        }
    }

    func refreshLevels() {
        let newBrightness = Brightness.get()
        let newVolume = Volume.get()
        let newMuted = Volume.isMuted
        let newKeyboard = KeyboardLight.get()
        if newBrightness != brightness { brightness = newBrightness }
        if newVolume != volume { volume = newVolume }
        if newMuted != muted { muted = newMuted }
        if newKeyboard != keyboardLight { keyboardLight = newKeyboard }
    }
}
