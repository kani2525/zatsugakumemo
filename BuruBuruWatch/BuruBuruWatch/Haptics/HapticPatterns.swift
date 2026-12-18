import CoreHaptics

/// 振動の種類ごとの Core Haptics パターン。
///
/// どのパターンも、先頭（relativeTime: 0）にくっきりした「トン」を置いてある。
/// これが秒の切り替わりの瞬間にあたる。
/// 強さ（intensity）と鋭さ（sharpness）は 0.0〜1.0 で、ここを変えると振動の感じを調整できる。
extension TickKind {
    func makePattern() throws -> CHHapticPattern {
        switch self {
        case .second:
            return try CHHapticPattern(events: [
                .tap(intensity: 0.45, sharpness: 0.5),
            ], parameters: [])

        case .tenSeconds:
            return try CHHapticPattern(events: [
                .tap(intensity: 0.8, sharpness: 0.7),
                .buzz(intensity: 0.6, sharpness: 0.5, duration: 0.06),
            ], parameters: [])

        case .halfMinute:
            return try CHHapticPattern(events: [
                .tap(intensity: 1.0, sharpness: 0.9),
                .buzz(intensity: 1.0, sharpness: 0.6, duration: 0.2),
            ], parameters: [])

        case .minute:
            return try CHHapticPattern(events: [
                .tap(intensity: 1.0, sharpness: 1.0),
                .buzz(intensity: 1.0, sharpness: 0.5, duration: 0.7),
            ], parameters: [])
        }
    }
}

private extension CHHapticEvent {
    /// 一瞬の「トン」。
    static func tap(intensity: Float, sharpness: Float, at time: TimeInterval = 0) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness),
            ],
            relativeTime: time
        )
    }

    /// 続けて「ブーッ」と鳴る振動。
    static func buzz(intensity: Float, sharpness: Float, duration: TimeInterval, at time: TimeInterval = 0) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness),
            ],
            relativeTime: time,
            duration: duration
        )
    }
}
