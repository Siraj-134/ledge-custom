import Foundation

/// Kept as a no-op compatibility shim. Keyboard backlight is now manual-only;
/// no ambient sensing, automatic switching, idle dimming, or fade control.
final class AmbientLightController {
    static let shared = AmbientLightController()
    static var isAvailable: Bool { false }

    func start() {}
    func stop() {}
}
