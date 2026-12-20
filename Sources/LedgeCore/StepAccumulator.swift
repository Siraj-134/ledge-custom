import Foundation

/// Turns continuous finger travel into stepped values, like the keyboard keys:
/// 16 steps normally, 64 ("quarter steps") for fine control.
public struct StepAccumulator {
    public private(set) var raw: Double
    public private(set) var value: Double

    public init(start: Double) {
        raw = Self.clamp(start)
        value = raw
    }

    /// Adds `delta` (fraction of the full range) and returns the new value when it lands on a new step.
    public mutating func apply(delta: Double, steps: Int) -> Double? {
        guard delta != 0, steps > 0 else { return nil }
        raw = Self.clamp(raw + delta)
        let stepped = (raw * Double(steps)).rounded() / Double(steps)
        // Never step against the direction of travel (e.g. snapping 0.53 down to 0.5 while moving up).
        guard stepped != value, (stepped > value) == (delta > 0) else { return nil }
        value = stepped
        return stepped
    }

    private static func clamp(_ x: Double) -> Double { min(1, max(0, x)) }
}

/// Milestone haptic helper: only triggers when hitting or crossing 0%, 25%, 50%, 75%, or 100%.
public enum MilestoneHaptics {
    public static let milestones: [Double] = [0.0, 0.25, 0.50, 0.75, 1.0]

    public static func crossed(from previous: Double, to next: Double) -> Bool {
        guard previous != next else { return false }
        let eps = 0.005
        for m in milestones {
            if m == 0.0 {
                if next <= eps && previous > eps { return true }
            } else if m == 1.0 {
                if next >= 1.0 - eps && previous < 1.0 - eps { return true }
            } else {
                let lo = min(previous, next)
                let hi = max(previous, next)
                if (lo < m && hi >= m) || (abs(next - m) <= eps && abs(previous - m) > eps) {
                    return true
                }
            }
        }
        return false
    }
}
