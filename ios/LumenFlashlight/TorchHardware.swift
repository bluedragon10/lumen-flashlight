import AVFoundation
import UIKit

/// Controls the iPhone's physical rear camera LED torch via AVFoundation
/// with real analog brightness levels (0.01...1.0) and safe screen brightness boosting.
@MainActor
final class TorchHardwareController {
    private let device: AVCaptureDevice?
    private var lastAppliedLevel: Float = -1.0
    private var originalScreenBrightness: CGFloat?

    var hasHardwareTorch: Bool {
        guard let device else { return false }
        return device.hasTorch && device.isTorchAvailable
    }

    init() {
        self.device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
            ?? AVCaptureDevice.default(for: .video)
    }

    /// Sets the rear LED brightness smoothly. Values <= 0.005 turn the torch completely off.
    func setTorchLevel(_ normalizedLevel: Double) {
        guard let device, device.hasTorch, device.isTorchAvailable else { return }
        let clamped: Float = normalizedLevel <= 0.005
            ? 0.0
            : min(1.0, max(0.01, Float(normalizedLevel)))

        // Avoid hammering lockForConfiguration on negligible analog changes.
        if abs(clamped - lastAppliedLevel) < 0.01 && !(clamped == 0.0 && lastAppliedLevel != 0.0) {
            return
        }

        do {
            try device.lockForConfiguration()
            defer { device.unlockForConfiguration() }
            if clamped == 0.0 {
                if device.torchMode != .off {
                    device.torchMode = .off
                }
            } else {
                try device.setTorchModeOn(level: clamped)
            }
            lastAppliedLevel = clamped
        } catch {
            // Silently ignore transient contention (e.g. system Control Center flashlight override).
        }
    }

    func turnOffTorch() {
        guard let device, device.hasTorch else { return }
        do {
            try device.lockForConfiguration()
            defer { device.unlockForConfiguration() }
            if device.torchMode != .off {
                device.torchMode = .off
            }
            lastAppliedLevel = 0.0
        } catch {
            // Ignore transient lock failures.
        }
    }

    func setKeepAwake(_ enabled: Bool) {
        UIApplication.shared.isIdleTimerDisabled = enabled
    }

    func setScreenBrightnessBoost(_ active: Bool) {
        guard let screen = activeScreen() else { return }
        if active {
            if originalScreenBrightness == nil {
                originalScreenBrightness = screen.brightness
            }
            screen.brightness = 1.0
        } else if let saved = originalScreenBrightness {
            screen.brightness = saved
            originalScreenBrightness = nil
        }
    }

    private func activeScreen() -> UIScreen? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }?
            .screen
    }
}
