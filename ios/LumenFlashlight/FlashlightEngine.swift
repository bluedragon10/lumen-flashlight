import Combine
import QuartzCore
import SwiftUI
import UIKit

@MainActor
final class FlashlightEngine: ObservableObject {
    // MARK: - Published Controls
    @Published var isOn: Bool = false
    @Published var isMomentary: Bool = false
    @Published var outputMode: OutputMode = .auto
    @Published var pattern: LightPattern = .steady
    @Published var lightMode: LightMode = .white
    @Published var colorTempKelvin: Double = 6500.0
    @Published var customColor: RGBColor = RGBColor(r: 1.0, g: 0.478, b: 0.2)
    @Published var brightness: Double = 0.85
    @Published var strobeHz: Double = 2.5
    @Published var rateMultiplier: Double = 1.0
    @Published var morseText: String = "HELP" {
        didSet {
            compiledMorse = CompiledMorse.compile(morseText)
            runStartTime = CACurrentMediaTime()
            persist()
        }
    }
    @Published var morseWpm: Double = 10.0
    @Published var customSteps: [Bool] = CustomPatternPreset.doubleTapSteps
    @Published var customStepMs: Double = 140.0
    @Published var savedPresets: [CustomPatternPreset] = []
    @Published var autoOffMinutes: Int = 0
    @Published var audioEnabled: Bool = false
    @Published var keepScreenAwake: Bool = true
    @Published var isScreenLampOpen: Bool = false
    @Published var isLampHudVisible: Bool = true
    @Published var showSafetyAlert: Bool = false
    @Published var pendingSafetyMessage: String = ""

    // MARK: - Live Telemetry
    @Published private(set) var currentLevel: Double = 0.0
    @Published private(set) var currentLedActive: Bool = false
    @Published private(set) var currentColor: RGBColor = RGBColor.fromKelvin(6500)
    @Published private(set) var statusLabel: String = "IDLE"
    @Published private(set) var activeMorseCharIndex: Int? = nil
    @Published private(set) var activeStepIndex: Int? = nil
    @Published private(set) var remainingTimerText: String? = nil
    @Published private(set) var wavePoints: [WavePoint] = []

    // MARK: - Internals
    let hardware = TorchHardwareController()
    private let audio = SignalAudioEngine()
    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)

    private var highFreqConfirmed: Bool = false
    private var timer: Timer?
    private var runStartTime: CFTimeInterval = CACurrentMediaTime()
    private var autoOffDeadline: Date? = nil
    private var lastWavePushTime: CFTimeInterval = 0
    private var nextWaveID: Int = 0
    private let maxWavePoints = 96

    private var compiledMorse: CompiledMorse = CompiledMorse.compile("HELP")
    private let compiledSOS: CompiledMorse = CompiledMorse.compile("SOS")

    private let storageKey = "lumen_flashlight_ios_v1"

    var hasHardwareTorch: Bool { hardware.hasHardwareTorch }

    var isActive: Bool { isOn || isMomentary }

    var baseColor: RGBColor {
        switch lightMode {
        case .white:
            return RGBColor.fromKelvin(colorTempKelvin)
        case .custom:
            return customColor
        default:
            let c = lightMode.presetRGB
            return RGBColor(r: c.r, g: c.g, b: c.b)
        }
    }

    var activeModeLabel: String {
        switch lightMode {
        case .white: return "White \(Int(colorTempKelvin))K"
        case .custom: return "Custom \(customColor.hexString)"
        default: return lightMode.name
        }
    }

    var effectiveOutputPercent: Int {
        Int((currentLevel * brightness * 100.0).rounded())
    }

    var usesHardwareTorch: Bool {
        switch outputMode {
        case .auto: return hardware.hasHardwareTorch
        case .led, .both: return true
        case .screen: return false
        }
    }

    var usesScreenDisplay: Bool {
        outputMode == .screen || outputMode == .both || (outputMode == .auto && !hardware.hasHardwareTorch)
    }

    private struct PersistedState: Codable {
        var outputMode: OutputMode
        var lightMode: LightMode
        var colorTempKelvin: Double
        var customColor: RGBColor
        var brightness: Double
        var morseText: String
        var morseWpm: Double
        var customSteps: [Bool]
        var customStepMs: Double
        var savedPresets: [CustomPatternPreset]
        var keepScreenAwake: Bool
    }

    init() {
        wavePoints = (0..<maxWavePoints).map { WavePoint(id: $0, level: 0.0, color: RGBColor.fromKelvin(6500)) }
        nextWaveID = maxWavePoints
        loadPersisted()
        compiledMorse = CompiledMorse.compile(morseText)
        currentColor = baseColor
        lightImpact.prepare()
        mediumImpact.prepare()
        startClock()
    }

    // MARK: - Controls
    func togglePower() {
        setPower(!isOn)
    }

    func setPower(_ nextOn: Bool) {
        if nextOn && needsSafetyConfirmation() {
            presentSafetyAlert()
            return
        }
        mediumImpact.impactOccurred()
        isOn = nextOn
        runStartTime = CACurrentMediaTime()
        if nextOn {
            armAutoOffTimer()
        } else {
            autoOffDeadline = nil
            remainingTimerText = nil
            if !isMomentary {
                hardware.turnOffTorch()
                audio.setToneActive(false, enabled: false)
            }
        }
        syncAwakeState()
    }

    func setMomentary(_ pressed: Bool) {
        guard pressed != isMomentary else { return }
        if pressed {
            lightImpact.impactOccurred()
        }
        isMomentary = pressed
        if !pressed && !isOn {
            hardware.turnOffTorch()
            audio.setToneActive(false, enabled: false)
        }
        syncAwakeState()
    }

    func selectPattern(_ next: LightPattern) {
        lightImpact.impactOccurred()
        pattern = next
        runStartTime = CACurrentMediaTime()
        activeMorseCharIndex = nil
        activeStepIndex = nil
        if isOn && needsSafetyConfirmation() {
            setPower(false)
            presentSafetyAlert()
        }
    }

    func selectLightMode(_ mode: LightMode) {
        lightImpact.impactOccurred()
        lightMode = mode
        persist()
    }

    func setOutputMode(_ mode: OutputMode) {
        lightImpact.impactOccurred()
        outputMode = mode
        if !usesHardwareTorch {
            hardware.turnOffTorch()
        }
        persist()
    }

    func toggleQuickSOS() {
        if pattern == .sos && isOn {
            setPower(false)
        } else {
            selectPattern(.sos)
            setPower(true)
        }
    }

    func updateStrobeHz(_ hz: Double) {
        strobeHz = max(0.5, min(12.0, hz))
        if isOn && needsSafetyConfirmation() {
            setPower(false)
            presentSafetyAlert()
        }
    }

    func confirmHighFrequencyFlash() {
        highFreqConfirmed = true
        showSafetyAlert = false
        setPower(true)
    }

    func openScreenLamp() {
        isScreenLampOpen = true
        isLampHudVisible = true
        hardware.setScreenBrightnessBoost(true)
        if !isOn {
            setPower(true)
        }
        syncAwakeState()
    }

    func closeScreenLamp() {
        isScreenLampOpen = false
        hardware.setScreenBrightnessBoost(false)
        syncAwakeState()
    }

    func cycleLampPattern() {
        let list = LightPattern.quickLampPatterns
        let idx = list.firstIndex(of: pattern) ?? 0
        selectPattern(list[(idx + 1) % list.count])
    }

    func toggleCustomStep(_ index: Int) {
        guard customSteps.indices.contains(index) else { return }
        lightImpact.impactOccurred()
        customSteps[index].toggle()
        persist()
    }

    func applyStepPreset(_ steps: [Bool]) {
        guard steps.count == 16 else { return }
        lightImpact.impactOccurred()
        customSteps = steps
        persist()
    }

    func saveCustomPreset(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmed.isEmpty ? "Pattern \(savedPresets.count + 1)" : String(trimmed.prefix(16))
        let preset = CustomPatternPreset(name: finalName, steps: customSteps, stepMs: customStepMs)
        savedPresets.insert(preset, at: 0)
        if savedPresets.count > 6 {
            savedPresets = Array(savedPresets.prefix(6))
        }
        persist()
    }

    func loadCustomPreset(_ preset: CustomPatternPreset) {
        customSteps = preset.steps
        customStepMs = preset.stepMs
        selectPattern(.custom)
        persist()
    }

    func deleteCustomPreset(_ preset: CustomPatternPreset) {
        savedPresets.removeAll { $0.id == preset.id }
        persist()
    }

    func setAutoOffMinutes(_ minutes: Int) {
        autoOffMinutes = minutes
        armAutoOffTimer()
    }

    func toggleAudio() {
        audioEnabled.toggle()
        if !audioEnabled {
            audio.setToneActive(false, enabled: false)
        }
    }

    func toggleKeepAwake() {
        keepScreenAwake.toggle()
        syncAwakeState()
        persist()
    }

    func handleScenePhaseChange(_ phase: ScenePhase) {
        if phase == .background {
            // Safely shut down LED & restore display brightness when leaving app.
            isOn = false
            isMomentary = false
            autoOffDeadline = nil
            remainingTimerText = nil
            hardware.turnOffTorch()
            hardware.setScreenBrightnessBoost(false)
            hardware.setKeepAwake(false)
            audio.stop()
        } else if phase == .active {
            startClock()
            syncAwakeState()
        }
    }

    func persist() {
        let payload = PersistedState(
            outputMode: outputMode,
            lightMode: lightMode,
            colorTempKelvin: colorTempKelvin,
            customColor: customColor,
            brightness: brightness,
            morseText: morseText,
            morseWpm: morseWpm,
            customSteps: customSteps,
            customStepMs: customStepMs,
            savedPresets: savedPresets,
            keepScreenAwake: keepScreenAwake
        )
        if let data = try? JSONEncoder().encode(payload) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    // MARK: - Private Clock & Signal Evaluation
    private func startClock() {
        guard timer == nil else { return }
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tick()
            }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func tick() {
        let now = CACurrentMediaTime()
        let elapsed = max(0.0, now - runStartTime)

        if isOn, let deadline = autoOffDeadline {
            let remaining = deadline.timeIntervalSinceNow
            if remaining <= 0 {
                setPower(false)
                return
            }
            let totalSec = Int(ceil(remaining))
            remainingTimerText = String(format: "%02d:%02d", totalSec / 60, totalSec % 60)
        } else if autoOffMinutes > 0 && !isOn {
            remainingTimerText = "\(autoOffMinutes)m armed"
        } else {
            remainingTimerText = nil
        }

        let sample = sampleSignal(elapsed: elapsed)
        let resolvedColor = sample.colorOverride ?? baseColor

        currentLevel = sample.level
        currentLedActive = sample.ledActive
        currentColor = resolvedColor
        statusLabel = sample.statusLabel
        activeMorseCharIndex = sample.activeMorseCharIndex
        activeStepIndex = sample.activeStepIndex

        // Drive physical rear camera LED with real analog brightness!
        if isActive && usesHardwareTorch {
            let torchLevel = sample.level * brightness
            hardware.setTorchLevel(torchLevel)
        } else {
            hardware.setTorchLevel(0.0)
        }

        // Drive optional audio tone
        let toneGate = isActive && (sample.ledActive || (pattern == .breathe && sample.level > 0.65))
        audio.setToneActive(toneGate, enabled: audioEnabled)

        // Push waveform sample (~25 Hz)
        if now - lastWavePushTime >= 0.04 {
            lastWavePushTime = now
            let plotLevel = isActive ? (sample.level * brightness) : 0.0
            wavePoints.append(WavePoint(id: nextWaveID, level: plotLevel, color: resolvedColor))
            nextWaveID += 1
            if wavePoints.count > maxWavePoints {
                wavePoints.removeFirst(wavePoints.count - maxWavePoints)
            }
        }
    }

    private func sampleSignal(elapsed: Double) -> SignalSample {
        if isMomentary {
            return SignalSample(
                level: 1.0,
                ledActive: true,
                colorOverride: nil,
                statusLabel: "FLASH HOLD",
                activeMorseCharIndex: nil,
                activeStepIndex: nil
            )
        }
        guard isOn else {
            return SignalSample(
                level: 0.0,
                ledActive: false,
                colorOverride: nil,
                statusLabel: "IDLE",
                activeMorseCharIndex: nil,
                activeStepIndex: nil
            )
        }

        switch pattern {
        case .steady:
            return SignalSample(
                level: 1.0,
                ledActive: true,
                colorOverride: nil,
                statusLabel: "STEADY ON",
                activeMorseCharIndex: nil,
                activeStepIndex: nil
            )

        case .strobe:
            let period = 1.0 / max(0.5, strobeHz)
            let phase = elapsed.truncatingRemainder(dividingBy: period) / period
            let on = phase < 0.36
            return SignalSample(
                level: on ? 1.0 : 0.0,
                ledActive: on,
                colorOverride: nil,
                statusLabel: String(format: "%.1f Hz", strobeHz),
                activeMorseCharIndex: nil,
                activeStepIndex: nil
            )

        case .sos:
            return compiledSOS.evaluate(
                elapsedSeconds: elapsed,
                wpm: max(4.0, (10.0 * rateMultiplier).rounded()),
                prefix: "SOS"
            )

        case .morse:
            return compiledMorse.evaluate(
                elapsedSeconds: elapsed,
                wpm: morseWpm,
                prefix: "MORSE"
            )

        case .beacon:
            let period = 2.2 / rateMultiplier
            let t = elapsed.truncatingRemainder(dividingBy: period)
            let on = (t < 0.11 / rateMultiplier) ||
                (t >= 0.23 / rateMultiplier && t < 0.34 / rateMultiplier)
            return SignalSample(
                level: on ? 1.0 : 0.0,
                ledActive: on,
                colorOverride: nil,
                statusLabel: on ? "BEACON PULSE" : "BEACON REST",
                activeMorseCharIndex: nil,
                activeStepIndex: nil
            )

        case .breathe:
            let period = 2.8 / rateMultiplier
            let phase = elapsed.truncatingRemainder(dividingBy: period) / period
            let wave = pow(0.5 - 0.5 * cos(phase * 2.0 * Double.pi), 1.35)
            let level = 0.08 + 0.92 * wave
            return SignalSample(
                level: level,
                ledActive: level > 0.52,
                colorOverride: nil,
                statusLabel: "BREATHE \(Int((level * 100).rounded()))%",
                activeMorseCharIndex: nil,
                activeStepIndex: nil
            )

        case .candle:
            let flicker = 0.74
                + 0.12 * sin(elapsed * 7.3)
                + 0.08 * sin(elapsed * 13.7 + 1.2)
                + 0.05 * sin(elapsed * 23.1 + 0.4)
                + 0.04 * cos(elapsed * 31.4)
            let level = max(0.32, min(1.0, flicker))
            let flame: RGBColor?
            if lightMode == .white || lightMode == .warm || lightMode == .candle {
                flame = level > 0.80
                    ? RGBColor(r: 1.0, g: 0.761, b: 0.400)
                    : (level > 0.62
                        ? RGBColor(r: 1.0, g: 0.616, b: 0.231)
                        : RGBColor(r: 1.0, g: 0.482, b: 0.110))
            } else {
                flame = nil
            }
            return SignalSample(
                level: level,
                ledActive: level > 0.55,
                colorOverride: flame,
                statusLabel: "FLAME FLICKER",
                activeMorseCharIndex: nil,
                activeStepIndex: nil
            )

        case .emergency:
            let period = 0.92 / rateMultiplier
            let t = elapsed.truncatingRemainder(dividingBy: period) / period
            var on = false
            var color = RGBColor(r: 0.937, g: 0.267, b: 0.267)
            var side = "RED"
            if t < 0.42 {
                let l = t / 0.42
                on = l < 0.22 || (l >= 0.38 && l < 0.60) || (l >= 0.76 && l < 0.98)
            } else if t >= 0.50 && t < 0.92 {
                let l = (t - 0.50) / 0.42
                on = l < 0.22 || (l >= 0.38 && l < 0.60) || (l >= 0.76 && l < 0.98)
                color = RGBColor(r: 0.231, g: 0.510, b: 0.965)
                side = "BLUE"
            }
            return SignalSample(
                level: on ? 1.0 : 0.0,
                ledActive: on,
                colorOverride: color,
                statusLabel: on ? "ALERT · \(side)" : "ALERT · GAP",
                activeMorseCharIndex: nil,
                activeStepIndex: nil
            )

        case .heartbeat:
            let period = 1.15 / rateMultiplier
            let p = elapsed.truncatingRemainder(dividingBy: period) / period
            var level = 0.04
            if p < 0.11 {
                level = sin((p / 0.11) * Double.pi)
            } else if p >= 0.19 && p < 0.31 {
                level = 0.86 * sin(((p - 0.19) / 0.12) * Double.pi)
            } else if p >= 0.31 && p < 0.55 {
                level = 0.12 * exp(-(p - 0.31) * 14.0)
            }
            return SignalSample(
                level: level,
                ledActive: level > 0.42,
                colorOverride: nil,
                statusLabel: level > 0.42 ? "PULSE" : "REST",
                activeMorseCharIndex: nil,
                activeStepIndex: nil
            )

        case .custom:
            let stepSec = max(0.06, customStepMs / 1000.0)
            let idx = Int(elapsed / stepSec) % 16
            let on = customSteps.indices.contains(idx) ? customSteps[idx] : false
            return SignalSample(
                level: on ? 1.0 : 0.0,
                ledActive: on,
                colorOverride: nil,
                statusLabel: String(format: "STEP %02d/16", idx + 1),
                activeMorseCharIndex: nil,
                activeStepIndex: idx
            )
        }
    }

    private func needsSafetyConfirmation() -> Bool {
        if highFreqConfirmed { return false }
        if pattern == .emergency { return true }
        if pattern == .strobe && strobeHz >= 3.0 { return true }
        return false
    }

    private func presentSafetyAlert() {
        pendingSafetyMessage = pattern == .emergency
            ? "Emergency alternates rapid red and blue flashes. Continue only if comfortable with flashing lights."
            : String(format: "Strobe is set to %.1f Hz (rapid flashing). Continue only if comfortable with flashing lights.", strobeHz)
        showSafetyAlert = true
    }

    private func armAutoOffTimer() {
        if isOn && autoOffMinutes > 0 {
            autoOffDeadline = Date().addingTimeInterval(Double(autoOffMinutes * 60))
        } else {
            autoOffDeadline = nil
            remainingTimerText = autoOffMinutes > 0 ? "\(autoOffMinutes)m armed" : nil
        }
    }

    private func syncAwakeState() {
        hardware.setKeepAwake((isOn || isScreenLampOpen) && keepScreenAwake)
    }

    private func loadPersisted() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode(PersistedState.self, from: data) else {
            return
        }
        outputMode = decoded.outputMode
        lightMode = decoded.lightMode
        colorTempKelvin = decoded.colorTempKelvin
        customColor = decoded.customColor
        brightness = decoded.brightness
        morseText = decoded.morseText
        morseWpm = decoded.morseWpm
        if decoded.customSteps.count == 16 {
            customSteps = decoded.customSteps
        }
        customStepMs = decoded.customStepMs
        savedPresets = decoded.savedPresets
        keepScreenAwake = decoded.keepScreenAwake
    }
}
