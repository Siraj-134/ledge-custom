import AppKit
import SwiftUI

/// Locks both keyboard and trackpad with NO timer for effortless cleaning.
/// Unlock by holding `Esc` for 2.0 seconds (shows live progress on a transparent Liquid Glass pill).
final class CleaningModeController: ObservableObject {
    static let shared = CleaningModeController()

    @Published var isActive = false
    @Published var unlockProgress: Double = 0

    private var panel: NSPanel?
    private var escHoldStart: Double?
    private var progressTimer: Timer?
    private let requiredHoldSeconds = 2.0

    var onUnlockComplete: (() -> Void)?

    func activate() {
        guard !isActive else { return }
        isActive = true
        unlockProgress = 0
        escHoldStart = nil
        showOverlay()
    }

    func deactivate() {
        guard isActive else { return }
        isActive = false
        unlockProgress = 0
        escHoldStart = nil
        progressTimer?.invalidate()
        progressTimer = nil
        panel?.orderOut(nil)
        onUnlockComplete?()
    }

    /// Called by PointerControl's event tap whenever `Esc` (keyCode 53) goes down or up during Cleaning Mode.
    func handleEscape(isDown: Bool, isRepeat: Bool) {
        guard isActive else { return }
        if isDown {
            if isRepeat || escHoldStart != nil { return }
            let start = ProcessInfo.processInfo.systemUptime
            escHoldStart = start
            progressTimer?.invalidate()
            progressTimer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { [weak self] _ in
                guard let self, let holdStart = self.escHoldStart else { return }
                let elapsed = ProcessInfo.processInfo.systemUptime - holdStart
                self.unlockProgress = min(1, elapsed / self.requiredHoldSeconds)
                if elapsed >= self.requiredHoldSeconds {
                    self.deactivate()
                }
            }
        } else {
            escHoldStart = nil
            progressTimer?.invalidate()
            progressTimer = nil
            withAnimation(.easeOut(duration: 0.15)) {
                unlockProgress = 0
            }
        }
    }

    private func showOverlay() {
        if panel == nil {
            let p = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            p.isOpaque = false
            p.backgroundColor = .clear
            p.hasShadow = false
            p.ignoresMouseEvents = true
            p.level = .screenSaver
            p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
            let host = NSHostingView(rootView: CleaningOverlayView(controller: self))
            host.wantsLayer = true
            host.layer?.backgroundColor = .clear
            p.contentView = host
            p.setContentSize(host.fittingSize)
            panel = p
        }
        guard let panel, let screen = NSScreen.main else { return }
        let size = panel.frame.size
        panel.setFrameOrigin(NSPoint(
            x: (screen.frame.midX - size.width / 2).rounded(),
            y: (screen.visibleFrame.maxY - size.height - 20).rounded()
        ))
        panel.orderFrontRegardless()
    }
}

private struct CleaningOverlayView: View {
    @ObservedObject var controller: CleaningModeController
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let fg: Color = colorScheme == .dark ? .white : .black
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.orange)
                Text("Cleaning Mode — Hold Esc (2s) to unlock")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(fg.opacity(0.95))
                    .lineLimit(1)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(fg.opacity(0.20))
                    Capsule()
                        .fill(Color.orange)
                        .frame(width: max(0, proxy.size.width * controller.unlockProgress))
                }
            }
            .frame(height: 4)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .frame(width: 340)
        .modifier(VorssaintLiquidGlass(cornerRadius: 24))
    }
}
