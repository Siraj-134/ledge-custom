import AppKit
import LedgeCore
import SwiftUI

/// What a HUD shows: which control and its level.
struct HUDContent: Equatable {
    var action: EdgeAction
    var value: Double
    var muted = false

    var symbol: String {
        switch action {
        case .brightness: return "sun.max.fill"
        case .volume:
            if muted || value == 0 { return "speaker.slash.fill" }
            return value < 0.34 ? "speaker.wave.1.fill" : value < 0.67 ? "speaker.wave.2.fill" : "speaker.wave.3.fill"
        case .keyboardBacklight: return value == 0 ? "light.min" : "light.max"
        case .off: return "circle"
        }
    }

    var tint: Color {
        switch action {
        case .brightness: return .orange
        case .volume: return .blue
        case .keyboardBacklight: return .purple
        case .off: return .gray
        }
    }
}

/// Shows the 340×46 pt Apple Liquid Glass HUD matching `vorssaint-utils`:
/// pure `Color.clear.glassEffect(.clear, in: Capsule())` with `.environment(\.appearsActive, true)`
/// and `.materialActiveAppearance(.active)` inside a shadowless borderless `NSPanel`.
final class HUDPresenter {
    var style: HUDStyle = .system
    var colorMode: HUDColorMode = .colorful
    private lazy var edgeHUD = FloatingHUD(placement: .edge) { EdgeHUDView(model: $0) }
    private lazy var glassHUD = FloatingHUD(placement: .topCenter) { LiquidGlassStripView(model: $0) }
    private lazy var toastHUD = FloatingHUD(placement: .bottomCenter) { ToastView(model: $0) }

    func toast(_ text: String, symbol: String) {
        guard style != .off else { return }
        toastHUD.showToast(text, symbol: symbol, colorMode: colorMode)
    }

    func show(_ content: HUDContent, on edge: Side?, steps: Int) {
        switch style {
        case .off:
            return
        case .system:
            glassHUD.show(content, edge: edge ?? .top, steps: steps, colorMode: colorMode)
        case .edge:
            edgeHUD.show(content, edge: edge ?? .right, steps: steps, colorMode: colorMode)
        }
    }
}

// MARK: - Floating HUD windows

final class HUDModel: ObservableObject {
    @Published var content = HUDContent(action: .volume, value: 0)
    @Published var edge: Side = .right
    @Published var steps = 16
    @Published var colorMode: HUDColorMode = .colorful
    @Published var toastText = ""
    @Published var toastSymbol = "checkmark"
}

/// Shadowless borderless `NSPanel` hosting SwiftUI Liquid Glass (`hasShadow = false` prevents macOS
/// from painting a dark muddy vignette inside the glass capsule).
private final class FloatingHUD {
    enum Placement { case edge, topCenter, bottomCenter }

    private let model = HUDModel()
    private let panel: NSPanel
    private let host: NSView
    private let placement: Placement
    private var hideWork: DispatchWorkItem?

    init<Content: View>(placement: Placement, @ViewBuilder content: (HUDModel) -> Content) {
        self.placement = placement
        panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        let hosting = NSHostingView(rootView: content(model))
        hosting.wantsLayer = true
        hosting.layer?.backgroundColor = .clear
        host = hosting
        host.setFrameSize(host.fittingSize)
        panel.contentView = host
        panel.setContentSize(host.fittingSize)
        panel.alphaValue = 0
    }

    func show(_ content: HUDContent, edge: Side, steps: Int, colorMode: HUDColorMode) {
        model.content = content
        model.edge = edge
        model.steps = steps
        model.colorMode = colorMode
        host.layoutSubtreeIfNeeded()
        panel.setContentSize(host.fittingSize)
        present(edge: edge)
    }

    func showToast(_ text: String, symbol: String, colorMode: HUDColorMode) {
        model.toastText = text
        model.toastSymbol = symbol
        model.colorMode = colorMode
        host.layoutSubtreeIfNeeded()
        panel.setContentSize(host.fittingSize)
        present(edge: .top)
    }

    private func present(edge: Side) {
        position(edge: edge)
        hideWork?.cancel()
        if panel.alphaValue < 1 {
            panel.orderFrontRegardless()
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.12
                panel.animator().alphaValue = 1
            }
        }
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            NSAnimationContext.runAnimationGroup({ context in
                context.duration = 0.24
                self.panel.animator().alphaValue = 0
            }, completionHandler: { [weak self] in
                if self?.panel.alphaValue == 0 { self?.panel.orderOut(nil) }
            })
        }
        hideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.15, execute: work)
    }

    private func position(edge: Side) {
        let screen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main
        guard let screen else { return }
        let size = panel.frame.size
        let visible = screen.visibleFrame
        switch placement {
        case .edge:
            let x = edge == .left ? visible.minX + 6 : visible.maxX - size.width - 6
            panel.setFrameOrigin(NSPoint(x: x, y: visible.midY - size.height / 2))
        case .topCenter:
            // Keep the main level HUD in the top-center lane.
            panel.setFrameOrigin(NSPoint(x: (screen.frame.midX - size.width / 2).rounded(),
                                         y: (visible.maxY - size.height + 2).rounded()))
        case .bottomCenter:
            // Safety/status toasts live below the main indicator, away from the top HUD.
            panel.setFrameOrigin(NSPoint(x: (screen.frame.midX - size.width / 2).rounded(),
                                         y: (visible.minY + 42).rounded()))
        }
    }
}

/// Vorssaint-style active Liquid Glass backdrop for floating HUD pills.
struct VorssaintLiquidGlass: ViewModifier {
    var cornerRadius: CGFloat? = nil

    func body(content: Content) -> some View {
        Group {
            if let radius = cornerRadius {
                let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
                content.background {
                    glassBackdrop(in: shape)
                }
            } else {
                let shape = Capsule()
                content.background {
                    glassBackdrop(in: shape)
                }
            }
        }
        .padding(10)
    }

    @ViewBuilder
    private func glassBackdrop<S: Shape>(in shape: S) -> some View {
#if compiler(>=6.2)
        if #available(macOS 26, *) {
            Color.clear
                .glassEffect(.clear, in: shape)
                .environment(\.appearsActive, true)
                .materialActiveAppearance(.active)
        } else {
            shape.fill(.ultraThinMaterial)
        }
#else
        shape.fill(.ultraThinMaterial)
#endif
    }
}

/// 340×46 pt clean single-row HUD with pure Vorssaint-style Liquid Glass.
private struct LiquidGlassStripView: View {
    @ObservedObject var model: HUDModel
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let content = model.content
        let isMuted = content.action == .volume && (content.muted || content.value == 0)
        let level = isMuted ? 0 : min(1, max(0, content.value))
        let colorful = model.colorMode == .colorful
        let isDark = colorScheme == .dark
        let baseFG: Color = isDark ? .white : .black
        let accent: Color = isMuted ? baseFG.opacity(0.38) : (colorful ? content.tint : baseFG)
        let symbolColor: Color = isMuted ? baseFG.opacity(0.60) : (colorful ? content.tint : baseFG)

        HStack(spacing: 12) {
            Image(systemName: content.symbol)
                .font(.system(size: 16.5, weight: .semibold))
                .foregroundStyle(symbolColor)
                .symbolEffect(.bounce, value: isMuted)
                .frame(width: 22, alignment: .center)

            GeometryReader { proxy in
                let trackH: CGFloat = 6.0
                let w = proxy.size.width
                let fillW = max(trackH, w * level)
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(baseFG.opacity(isDark ? 0.22 : 0.16))
                        .frame(height: trackH)
                    Capsule()
                        .fill(accent)
                        .frame(width: fillW, height: trackH)
                        .opacity(level > 0 ? 1 : 0)
                }
                .frame(maxHeight: .infinity)
            }
            .frame(height: 18)
            .animation(.interpolatingSpring(stiffness: 320, damping: 24), value: level)

            Text(isMuted ? "Muted" : "\(Int((level * 100).rounded()))%")
                .font(.system(size: isMuted ? 13.5 : 15, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(isMuted ? baseFG.opacity(0.68) : baseFG.opacity(0.95))
                .contentTransition(.numericText())
                .frame(width: 50, alignment: .trailing)
                .lineLimit(1)
        }
        .padding(.horizontal, 18)
        .frame(width: 340, height: 46)
        .modifier(VorssaintLiquidGlass())
    }
}

/// Optional vertical Edge Bar mode with matching pure Liquid Glass.
private struct EdgeHUDView: View {
    @ObservedObject var model: HUDModel
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let content = model.content
        let isMuted = content.action == .volume && (content.muted || content.value == 0)
        let level = isMuted ? 0 : min(1, max(0, content.value))
        let isDark = colorScheme == .dark
        let baseFG: Color = isDark ? .white : .black
        let accent: Color = isMuted ? baseFG.opacity(0.38) : (model.colorMode == .colorful ? content.tint : baseFG)

        VStack(spacing: 10) {
            Text(isMuted ? "Mute" : "\(Int((level * 100).rounded()))")
                .font(.system(size: isMuted ? 10.5 : 13.5, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(isMuted ? baseFG.opacity(0.68) : baseFG.opacity(0.95))
            GeometryReader { proxy in
                ZStack(alignment: .bottom) {
                    Capsule().fill(baseFG.opacity(isDark ? 0.22 : 0.16))
                    Capsule()
                        .fill(accent)
                        .frame(height: max(proxy.size.width, proxy.size.height * level))
                        .opacity(level == 0 ? 0 : 1)
                }
            }
            .frame(width: 8)
            .animation(.interpolatingSpring(stiffness: 320, damping: 24), value: level)
            Image(systemName: content.symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(accent)
                .frame(height: 18)
        }
        .padding(.vertical, 16)
        .frame(width: 48, height: 240)
        .modifier(VorssaintLiquidGlass())
    }
}

/// Matching 46pt-tall Liquid Glass confirmation pulse pill (Paste, Play/Pause, etc.).
private struct ToastView: View {
    @ObservedObject var model: HUDModel
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let isDark = colorScheme == .dark
        let baseFG: Color = isDark ? .white : .black
        HStack(spacing: 9) {
            Image(systemName: model.toastSymbol)
                .font(.system(size: 15.5, weight: .semibold))
                .foregroundStyle(model.colorMode == .colorful ? Color.accentColor : baseFG)
            Text(model.toastText)
                .font(.system(size: 14.5, weight: .semibold))
                .foregroundStyle(baseFG.opacity(0.95))
                .lineLimit(1)
        }
        .padding(.horizontal, 20)
        .frame(height: 46)
        .fixedSize()
        .modifier(VorssaintLiquidGlass())
    }
}
