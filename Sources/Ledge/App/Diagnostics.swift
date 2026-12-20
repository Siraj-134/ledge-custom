import AppKit
import LedgeCore

enum Diagnostics {
    static func printReport() {
        let monitor = TrackpadMonitor.shared
        monitor.start()
        print("App: Ledge Custom (app.ledge.siraj.custom)")
        print("Trackpads: \(monitor.devices.count)")
        for device in monitor.devices {
            print(String(format: "  • family %d, %@, id 0x%llx, %.1f × %.1f mm",
                         device.familyID, device.isBuiltIn ? "built-in" : "external",
                         device.multitouchID, device.surface.widthMM, device.surface.heightMM))
        }
        monitor.stop()

        func percent(_ value: Double?) -> String { value.map { "\(Int(($0 * 100).rounded()))%" } ?? "unavailable" }
        print("Brightness: \(percent(Brightness.get())) (built-in display \(Brightness.builtInDisplay.map(String.init) ?? "none"))")
        print("Volume: \(percent(Volume.get()))\(Volume.isMuted ? " (muted)" : "")")
        print("Keyboard light: \(KeyboardLight.isAvailable ? percent(KeyboardLight.get()) : "unavailable")")
        print("Top edge: interchangeable top-center slider (top-left & top-right corners preserved)")
        print("HUD style: Native NSGlassEffectView .regular (340x46 pt)")
        print("Haptics: original Ledge (ticks every 1/16, bump at 0% & 100%)")
        print("Cleaning Mode: keyboard + trackpad lock (hold Esc 2s to unlock)")
        print("Accessibility: \(AXIsProcessTrusted() ? "granted" : "not granted")")
    }

    /// Flashes the HUDs (including Muted state and Pasted toast) without altering levels.
    /// Supports `--dark`, `--light`, and `--both-twice`.
    static func hudTest() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let presenter = HUDPresenter()
        presenter.style = .system
        presenter.colorMode = .colorful

        let args = CommandLine.arguments
        let modes: [(String, NSAppearance?)]
        if args.contains("--both-twice") {
            modes = [
                ("Dark (1/2)", NSAppearance(named: .darkAqua)),
                ("Dark (2/2)", NSAppearance(named: .darkAqua)),
                ("Light (1/2)", NSAppearance(named: .aqua)),
                ("Light (2/2)", NSAppearance(named: .aqua)),
            ]
        } else if args.contains("--dark") {
            modes = [("Dark", NSAppearance(named: .darkAqua))]
        } else if args.contains("--light") {
            modes = [("Light", NSAppearance(named: .aqua))]
        } else {
            modes = [("Auto", nil)]
        }

        let samples: [(HUDContent, Side, String)] = [
            (HUDContent(action: .keyboardBacklight, value: KeyboardLight.get() ?? 0.62), .top, "Keyboard Brightness"),
            (HUDContent(action: .volume, value: Volume.get() ?? 0.45, muted: false), .right, "Volume"),
            (HUDContent(action: .volume, value: 0, muted: true), .right, "Volume (Muted)"),
            (HUDContent(action: .brightness, value: Brightness.get() ?? 0.68), .left, "Display Brightness"),
        ]

        for (modeLabel, appearance) in modes {
            app.appearance = appearance
            print("=== Mode: \(modeLabel) ===")
            for (content, edge, label) in samples {
                print("Showing HUD: \(label) (\(content.muted ? "Muted" : "\(Int((content.value * 100).rounded()))%"))")
                presenter.show(content, on: edge, steps: 16)
                RunLoop.main.run(until: Date().addingTimeInterval(0.75))
            }
            presenter.toast("Pasted", symbol: "doc.on.clipboard")
            RunLoop.main.run(until: Date().addingTimeInterval(0.75))
        }
        print("HUD test complete.")
    }
}
