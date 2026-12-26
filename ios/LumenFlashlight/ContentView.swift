import SwiftUI

private enum ControlTab: String, CaseIterable, Identifiable {
    case patterns = "Patterns"
    case modes = "Colors"
    case morse = "Morse"
    case custom = "Custom"
    case settings = "Settings"

    var id: String { rawValue }
}

struct ContentView: View {
    @EnvironmentObject private var engine: FlashlightEngine
    @State private var selectedTab: ControlTab = .patterns
    @State private var presetNameDraft: String = ""
    @State private var customColorDraft: Color = Color(red: 1.0, green: 0.478, blue: 0.2)
    @FocusState private var focusedField: Bool

    var body: some View {
        ZStack {
            Color(red: 0.047, green: 0.055, blue: 0.075)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    headerBar
                    emitterCard
                    slidersCard
                    waveformCard
                    controlDeckCard
                }
                .padding(.horizontal, 14)
                .padding(.top, 10)
                .padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)

            if engine.isScreenLampOpen {
                ScreenLampOverlay()
                    .transition(.opacity)
                    .zIndex(50)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: engine.isScreenLampOpen)
        .alert("Flashing Light Caution", isPresented: $engine.showSafetyAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Allow & Continue") {
                engine.confirmHighFrequencyFlash()
            }
        } message: {
            Text(engine.pendingSafetyMessage)
        }
        .onAppear {
            customColorDraft = engine.customColor.swiftUIColor
        }
    }

    // MARK: - Header
    private var headerBar: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(red: 0.09, green: 0.10, blue: 0.14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
                    )
                Image(systemName: engine.isActive ? "flashlight.on.fill" : "flashlight.off.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.accentColor)
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 1) {
                Text("Lumen")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                Text(engine.hasHardwareTorch ? "Hardware LED & Screen Lamp" : "Simulator · Screen Lamp")
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.6))
            }

            Spacer(minLength: 8)

            Picker("Output", selection: Binding(
                get: { engine.outputMode },
                set: { engine.setOutputMode($0) }
            )) {
                ForEach(OutputMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 190)
        }
        .padding(.bottom, 6)
    }

    // MARK: - Optical Emitter Card
    private var emitterCard: some View {
        let base = engine.currentColor
        let eff = engine.isActive ? max(0.0, min(1.0, engine.currentLevel * engine.brightness)) : 0.0
        let iconDark = engine.isActive && eff > 0.45 && base.luminance > 0.45

        return VStack(spacing: 0) {
            ZStack {
                RadialGradient(
                    colors: [
                        Color(red: 0.13, green: 0.15, blue: 0.19),
                        Color(red: 0.05, green: 0.06, blue: 0.08),
                        Color(red: 0.03, green: 0.035, blue: 0.05)
                    ],
                    center: UnitPoint(x: 0.5, y: 0.42),
                    startRadius: 10,
                    endRadius: 210
                )

                // Ambient glow bloom
                RadialGradient(
                    colors: [base.swiftUIColor.opacity(0.75 * eff), base.swiftUIColor.opacity(0.18 * eff), .clear],
                    center: UnitPoint(x: 0.5, y: 0.45),
                    startRadius: 12,
                    endRadius: 190
                )
                .allowsHitTesting(false)

                VStack(spacing: 16) {
                    // Status chips
                    HStack {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(engine.isActive ? (engine.currentLedActive ? Color.green : Color.yellow) : Color.gray)
                                .frame(width: 8, height: 8)
                            Text(statusChipText)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(Color.black.opacity(0.45)))
                        .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 1))

                        Spacer()

                        Text(engine.remainingTimerText ?? (engine.isActive ? engine.statusLabel : "READY"))
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundColor(.white.opacity(0.9))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(Color.black.opacity(0.45)))
                            .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 1))
                    }

                    // Lens Power Button
                    Button(action: { engine.togglePower() }) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(white: 0.22), Color(white: 0.08), Color(white: 0.16)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 158, height: 158)
                                .shadow(color: .black.opacity(0.65), radius: 18, x: 0, y: 10)

                            Circle()
                                .fill(
                                    engine.isActive
                                        ? AnyShapeStyle(
                                            RadialGradient(
                                                colors: [.white, base.swiftUIColor.opacity(0.95), base.swiftUIColor.opacity(0.55)],
                                                center: .center,
                                                startRadius: 2,
                                                endRadius: 68
                                            )
                                        )
                                        : AnyShapeStyle(
                                            RadialGradient(
                                                colors: [Color(white: 0.16), Color(white: 0.07)],
                                                center: .center,
                                                startRadius: 2,
                                                endRadius: 68
                                            )
                                        )
                                )
                                .frame(width: 124, height: 124)
                                .opacity(engine.isActive ? (0.25 + eff * 0.75) : 1.0)
                                .shadow(
                                    color: base.swiftUIColor.opacity(engine.isActive ? eff * 0.65 : 0.0),
                                    radius: 14 + eff * 28
                                )

                            Circle()
                                .stroke(Color.white.opacity(0.16), lineWidth: 1)
                                .frame(width: 104, height: 104)

                            Circle()
                                .stroke(Color.white.opacity(0.12), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                                .frame(width: 82, height: 82)

                            VStack(spacing: 4) {
                                Image(systemName: "power")
                                    .font(.system(size: 28, weight: .semibold))
                                Text(engine.isOn ? "ON" : "OFF")
                                    .font(.system(size: 12, weight: .bold))
                                    .tracking(1.4)
                            }
                            .foregroundColor(iconDark ? Color(red: 0.06, green: 0.09, blue: 0.16) : .white)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(engine.isOn ? "Turn flashlight off" : "Turn flashlight on")

                    VStack(spacing: 3) {
                        Text("\(engine.pattern.name) Beam")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        Text("\(engine.activeModeLabel) · \(Int((engine.brightness * 100).rounded()))% output")
                            .font(.system(size: 12))
                            .foregroundColor(Color.white.opacity(0.72))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 20)
            }
            .clipped()

            Divider().background(Color.white.opacity(0.08))

            // Momentary / Screen Lamp / Quick SOS bar
            HStack(spacing: 10) {
                HoldFlashButton()
                Button(action: { engine.openScreenLamp() }) {
                    VStack(spacing: 5) {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .font(.system(size: 15, weight: .semibold))
                        Text("Screen Lamp")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(red: 0.11, green: 0.125, blue: 0.165)))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.1), lineWidth: 1))
                    .foregroundColor(.white)
                }
                .buttonStyle(.plain)

                Button(action: { engine.toggleQuickSOS() }) {
                    let sosActive = engine.pattern == .sos && engine.isOn
                    VStack(spacing: 5) {
                        Image(systemName: "exclamationmark.shield.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.red)
                        Text("Quick SOS")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(red: 0.11, green: 0.125, blue: 0.165)))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(sosActive ? Color.red : Color.white.opacity(0.1), lineWidth: 1.2))
                    .foregroundColor(.white)
                }
                .buttonStyle(.plain)
            }
            .padding(12)
            .background(Color(red: 0.078, green: 0.090, blue: 0.122))
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.09), lineWidth: 1))
    }

    private var statusChipText: String {
        if !engine.isActive {
            return engine.hasHardwareTorch ? "LED READY" : "STANDBY"
        }
        if engine.usesHardwareTorch && engine.hasHardwareTorch {
            return engine.currentLedActive ? "LED \(engine.effectiveOutputPercent)%" : "LED PULSE"
        }
        return "SCREEN"
    }

    // MARK: - Brightness & Speed Sliders
    private var slidersCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label("Brightness (LED & Screen)", systemImage: "sun.max.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(Int((engine.brightness * 100).rounded()))%")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.68))
                }
                Slider(value: Binding(
                    get: { engine.brightness },
                    set: { engine.brightness = $0; engine.persist() }
                ), in: 0.05...1.0)
                .tint(.accentColor)
            }

            speedControlView
        }
        .padding(16)
        .cardSurface()
    }

    @ViewBuilder
    private var speedControlView: some View {
        switch engine.pattern {
        case .steady:
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Pattern Speed")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("Steady")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.65))
                }
                Text("Continuous beam. Real iPhone LED dims smoothly from 5% to 100%.")
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.58))
            }

        case .strobe:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Strobe Frequency")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Text(String(format: "%.1f Hz (%d BPM)", engine.strobeHz, Int((engine.strobeHz * 60).rounded())))
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.68))
                }
                Slider(value: Binding(
                    get: { engine.strobeHz },
                    set: { engine.updateStrobeHz($0) }
                ), in: 0.5...12.0, step: 0.5)
                .tint(.accentColor)
                Text(engine.strobeHz >= 3.0 ? "Caution: frequencies ≥ 3 Hz flash rapidly." : "Gentle pulse below 3 Hz.")
                    .font(.system(size: 12))
                    .foregroundColor(engine.strobeHz >= 3.0 ? .orange : Color.white.opacity(0.58))
            }

        case .morse:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Morse Speed")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(Int(engine.morseWpm)) WPM")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.68))
                }
                Slider(value: Binding(
                    get: { engine.morseWpm },
                    set: { engine.morseWpm = $0; engine.persist() }
                ), in: 4...22, step: 1)
                .tint(.accentColor)
                Text("Dot length: \(Int((1200.0 / engine.morseWpm).rounded())) ms (ITU 1:3:7 ratio).")
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.58))
            }

        case .custom:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Step Tempo")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(Int(engine.customStepMs)) ms / step")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.68))
                }
                Slider(value: Binding(
                    get: { engine.customStepMs },
                    set: { engine.customStepMs = $0; engine.persist() }
                ), in: 60...450, step: 10)
                .tint(.accentColor)
                Text(String(format: "%.2fs full 16-step loop.", (16.0 * engine.customStepMs) / 1000.0))
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.58))
            }

        default:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Cycle Rate")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Text(String(format: "%.1f× speed", engine.rateMultiplier))
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.68))
                }
                Slider(value: $engine.rateMultiplier, in: 0.5...2.5, step: 0.1)
                    .tint(.accentColor)
            }
        }
    }

    // MARK: - Live Signal Waveform
    private var waveformCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Signal Output Timeline")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Text("\(engine.effectiveOutputPercent)% · \(engine.statusLabel)")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(Color.white.opacity(0.65))
            }

            Canvas { context, size in
                let pts = engine.wavePoints
                guard pts.count > 1 else { return }

                // Dashed guide lines
                for frac in [0.25, 0.5, 0.75] {
                    var guide = Path()
                    let y = size.height * frac
                    guide.move(to: CGPoint(x: 0, y: y))
                    guide.addLine(to: CGPoint(x: size.width, y: y))
                    context.stroke(
                        guide,
                        with: .color(Color.white.opacity(0.1)),
                        style: StrokeStyle(lineWidth: 1, dash: [3, 4])
                    )
                }

                let pad: CGFloat = 8
                let plotH = size.height - pad * 2
                let stepX = size.width / CGFloat(pts.count - 1)

                for i in 1..<pts.count {
                    let p1 = pts[i - 1]
                    let p2 = pts[i]
                    let x1 = CGFloat(i - 1) * stepX
                    let y1 = pad + plotH * CGFloat(1.0 - p1.level)
                    let x2 = CGFloat(i) * stepX
                    let y2 = pad + plotH * CGFloat(1.0 - p2.level)

                    let segColor = p2.level > 0.02 ? p2.color.swiftUIColor : Color.gray.opacity(0.5)

                    if p2.level > 0.01 {
                        var fill = Path()
                        fill.move(to: CGPoint(x: x1, y: size.height - pad))
                        fill.addLine(to: CGPoint(x: x1, y: y1))
                        fill.addLine(to: CGPoint(x: x2, y: y2))
                        fill.addLine(to: CGPoint(x: x2, y: size.height - pad))
                        fill.closeSubpath()
                        context.fill(fill, with: .color(segColor.opacity(0.18)))
                    }

                    var line = Path()
                    line.move(to: CGPoint(x: x1, y: y1))
                    line.addLine(to: CGPoint(x: x2, y: y2))
                    context.stroke(
                        line,
                        with: .color(segColor),
                        style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                    )
                }
            }
            .frame(height: 86)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color(red: 0.055, green: 0.063, blue: 0.086)))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))
        }
        .padding(14)
        .cardSurface()
    }

    // MARK: - Tabbed Control Deck
    private var controlDeckCard: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(ControlTab.allCases) { tab in
                        Button(action: { selectedTab = tab }) {
                            Text(tab.rawValue)
                                .font(.system(size: 12, weight: .semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .fill(selectedTab == tab ? Color.accentColor : Color.clear)
                                )
                                .foregroundColor(selectedTab == tab ? Color(red: 0.055, green: 0.063, blue: 0.082) : Color.white.opacity(0.68))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(8)
            }

            Divider().background(Color.white.opacity(0.08))

            VStack(alignment: .leading, spacing: 14) {
                switch selectedTab {
                case .patterns: patternsPanel
                case .modes: lightModesPanel
                case .morse: morsePanel
                case .custom: customSequencerPanel
                case .settings: settingsPanel
                }
            }
            .padding(16)
        }
        .cardSurface()
    }

    private var patternsPanel: some View {
        let gridCols = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
        let mainPatterns = LightPattern.allCases.filter { $0 != .custom }

        return VStack(alignment: .leading, spacing: 10) {
            Text("Signal Patterns")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)

            LazyVGrid(columns: gridCols, spacing: 10) {
                ForEach(mainPatterns) { p in
                    let active = engine.pattern == p
                    Button(action: { engine.selectPattern(p) }) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(active ? Color.accentColor : Color(red: 0.08, green: 0.09, blue: 0.12))
                                    Image(systemName: p.systemImage)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(active ? Color(red: 0.06, green: 0.07, blue: 0.09) : Color.white.opacity(0.75))
                                }
                                .frame(width: 28, height: 28)

                                Spacer()

                                if p.isFlashingAlert {
                                    Text("Flash")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(.orange)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.orange.opacity(0.5), lineWidth: 1))
                                }
                            }
                            Text(p.name)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                            Text(p.subtitle)
                                .font(.system(size: 12))
                                .foregroundColor(Color.white.opacity(0.6))
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(active ? Color.accentColor.opacity(0.14) : Color(red: 0.105, green: 0.12, blue: 0.157)))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(active ? Color.accentColor : Color.white.opacity(0.08), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }

            // Full-width Custom Pattern row
            let customActive = engine.pattern == .custom
            Button(action: { engine.selectPattern(.custom) }) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(customActive ? Color.accentColor : Color(red: 0.08, green: 0.09, blue: 0.12))
                        Image(systemName: LightPattern.custom.systemImage)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(customActive ? Color(red: 0.06, green: 0.07, blue: 0.09) : Color.white.opacity(0.75))
                    }
                    .frame(width: 28, height: 28)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Custom Pattern")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                        Text("16-step beat sequence — edit in Custom tab")
                            .font(.system(size: 12))
                            .foregroundColor(Color.white.opacity(0.6))
                    }
                    Spacer()
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(customActive ? Color.accentColor.opacity(0.14) : Color(red: 0.105, green: 0.12, blue: 0.157)))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(customActive ? Color.accentColor : Color.white.opacity(0.08), lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    private var lightModesPanel: some View {
        let cols = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

        return VStack(alignment: .leading, spacing: 14) {
            Text("Light Modes & Color")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)

            LazyVGrid(columns: cols, spacing: 10) {
                ForEach(LightMode.allCases) { m in
                    let active = engine.lightMode == m
                    let swatch: Color = m == .custom
                        ? engine.customColor.swiftUIColor
                        : (m == .white ? RGBColor.fromKelvin(engine.colorTempKelvin).swiftUIColor : m.color)

                    Button(action: { engine.selectLightMode(m) }) {
                        VStack(alignment: .leading, spacing: 6) {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(swatch)
                                .frame(height: 34)
                                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.black.opacity(0.2), lineWidth: 1))
                            Text(m.name)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                            Text(m.subtitle)
                                .font(.system(size: 12))
                                .foregroundColor(Color.white.opacity(0.6))
                        }
                        .padding(9)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(active ? Color.accentColor.opacity(0.14) : Color(red: 0.105, green: 0.12, blue: 0.157)))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(active ? Color.accentColor : Color.white.opacity(0.08), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }

            Divider().background(Color.white.opacity(0.08))

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("White Temperature")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(Int(engine.colorTempKelvin))K")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.68))
                }
                Slider(value: Binding(
                    get: { engine.colorTempKelvin },
                    set: {
                        engine.colorTempKelvin = $0
                        engine.lightMode = .white
                        engine.persist()
                    }
                ), in: 2000...6500, step: 100)
                .tint(RGBColor.fromKelvin(engine.colorTempKelvin).swiftUIColor)
            }

            ColorPicker("Custom Tint", selection: Binding(
                get: { customColorDraft },
                set: {
                    customColorDraft = $0
                    engine.customColor = RGBColor.fromColor($0)
                    engine.lightMode = .custom
                    engine.persist()
                }
            ), supportsOpacity: false)
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(.white)

            Text("The iPhone rear camera LED emits fixed white light; color tints drive the full-screen Screen Lamp.")
                .font(.system(size: 12))
                .foregroundColor(Color.white.opacity(0.58))
        }
    }

    private var morsePanel: some View {
        let compiled = CompiledMorse.compile(engine.morseText)

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Morse Code Transmitter")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Button("Transmit") {
                    focusedField = false
                    engine.selectPattern(.morse)
                    engine.setPower(true)
                }
                .buttonStyle(.borderedProminent)
                .tint(.accentColor)
                .foregroundColor(Color(red: 0.06, green: 0.07, blue: 0.09))
                .font(.system(size: 12, weight: .bold))
            }

            HStack(spacing: 8) {
                TextField("Message (e.g. HELP)", text: $engine.morseText)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .focused($focusedField)
                    .font(.system(size: 16, design: .monospaced))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color(red: 0.055, green: 0.063, blue: 0.086)))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.14), lineWidth: 1))
                    .foregroundColor(.white)

                Button("Clear") {
                    engine.morseText = ""
                }
                .buttonStyle(.bordered)
                .tint(.white)
                .font(.system(size: 12, weight: .semibold))
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(["SOS", "HELP", "OK", "WATER", "HELLO"], id: \.self) { word in
                        Button(word) {
                            engine.morseText = word
                        }
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color(red: 0.105, green: 0.12, blue: 0.157)))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.12), lineWidth: 1))
                        .foregroundColor(.white)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Encoded Signal Ribbon")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)

                if compiled.chars.isEmpty {
                    Text("Type letters or numbers to generate Morse timing.")
                        .font(.system(size: 12))
                        .foregroundColor(Color.white.opacity(0.58))
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(Array(compiled.chars.enumerated()), id: \.offset) { idx, entry in
                                let isCurrent = engine.pattern == .morse && engine.isActive && engine.activeMorseCharIndex == idx
                                VStack(spacing: 2) {
                                    Text(entry.character == " " ? "␣" : String(entry.character))
                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                        .foregroundColor(.white)
                                    if !entry.displayCode.isEmpty {
                                        Text(entry.displayCode)
                                            .font(.system(size: 12, design: .monospaced))
                                            .foregroundColor(Color.white.opacity(0.72))
                                    }
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 6)
                                .background(RoundedRectangle(cornerRadius: 8).fill(isCurrent ? Color.accentColor.opacity(0.28) : Color(red: 0.055, green: 0.063, blue: 0.086)))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(isCurrent ? Color.accentColor : Color.white.opacity(0.12), lineWidth: 1))
                            }
                        }
                    }
                }
            }
        }
    }

    private var customSequencerPanel: some View {
        let cols = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Custom 16-Step Sequencer")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Button("Run") {
                    engine.selectPattern(.custom)
                    engine.setPower(true)
                }
                .buttonStyle(.borderedProminent)
                .tint(.accentColor)
                .foregroundColor(Color(red: 0.06, green: 0.07, blue: 0.09))
                .font(.system(size: 12, weight: .bold))
            }

            LazyVGrid(columns: cols, spacing: 8) {
                ForEach(0..<16, id: \.self) { i in
                    let isOn = engine.customSteps.indices.contains(i) ? engine.customSteps[i] : false
                    let isPlayhead = engine.pattern == .custom && engine.isActive && engine.activeStepIndex == i
                    Button(action: { engine.toggleCustomStep(i) }) {
                        VStack(spacing: 4) {
                            Text(String(format: "%02d", i + 1))
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                            Circle()
                                .fill(isOn ? Color.currentDark : Color.clear)
                                .overlay(Circle().stroke(isOn ? Color.currentDark : Color.white.opacity(0.5), lineWidth: 1))
                                .frame(width: 6, height: 6)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(isOn ? Color.accentColor : Color(red: 0.055, green: 0.063, blue: 0.086)))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(isPlayhead ? Color.white : (isOn ? Color.accentColor : Color.white.opacity(0.12)), lineWidth: isPlayhead ? 2 : 1)
                        )
                        .foregroundColor(isOn ? Color.currentDark : Color.white.opacity(0.75))
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 6) {
                Button("Double Tap") { engine.applyStepPreset(CustomPatternPreset.doubleTapSteps) }
                    .buttonStyle(.bordered).tint(.white).font(.system(size: 12))
                Button("Accelerate") { engine.applyStepPreset(CustomPatternPreset.accelerateSteps) }
                    .buttonStyle(.bordered).tint(.white).font(.system(size: 12))
                Button("Clear") { engine.applyStepPreset(Array(repeating: false, count: 16)) }
                    .buttonStyle(.bordered).tint(.white).font(.system(size: 12))
            }

            HStack(spacing: 8) {
                TextField("Preset name", text: $presetNameDraft)
                    .focused($focusedField)
                    .font(.system(size: 16))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(RoundedRectangle(cornerRadius: 9).fill(Color(red: 0.055, green: 0.063, blue: 0.086)))
                    .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.white.opacity(0.14), lineWidth: 1))
                    .foregroundColor(.white)

                Button("Save") {
                    engine.saveCustomPreset(name: presetNameDraft)
                    presetNameDraft = ""
                    focusedField = false
                }
                .buttonStyle(.bordered)
                .tint(.accentColor)
                .font(.system(size: 12, weight: .semibold))
            }

            if !engine.savedPresets.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(engine.savedPresets) { preset in
                            HStack(spacing: 4) {
                                Button(preset.name) {
                                    engine.loadCustomPreset(preset)
                                }
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white)

                                Button(action: { engine.deleteCustomPreset(preset) }) {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(Color.white.opacity(0.6))
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color(red: 0.105, green: 0.12, blue: 0.157)))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.12), lineWidth: 1))
                        }
                    }
                }
            }
        }
    }

    private var settingsPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Auto-Off Sleep Timer")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Text(engine.remainingTimerText ?? "Disabled")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.65))
                }
                HStack(spacing: 6) {
                    ForEach([0, 1, 5, 15, 30], id: \.self) { mins in
                        let active = engine.autoOffMinutes == mins
                        Button(mins == 0 ? "Off" : "\(mins)m") {
                            engine.setAutoOffMinutes(mins)
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(RoundedRectangle(cornerRadius: 8).fill(active ? Color.accentColor : Color(red: 0.055, green: 0.063, blue: 0.086)))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(active ? Color.accentColor : Color.white.opacity(0.12), lineWidth: 1))
                        .foregroundColor(active ? Color.currentDark : .white)
                    }
                }
            }
            .padding(12)
            .innerBox()

            Toggle(isOn: Binding(
                get: { engine.audioEnabled },
                set: { _ in engine.toggleAudio() }
            )) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Audio Signal Tone")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Soft chime synced with Morse, SOS & patterns")
                        .font(.system(size: 12))
                        .foregroundColor(Color.white.opacity(0.6))
                }
            }
            .tint(.accentColor)
            .padding(12)
            .innerBox()

            Toggle(isOn: Binding(
                get: { engine.keepScreenAwake },
                set: { _ in engine.toggleKeepAwake() }
            )) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Keep Screen Awake")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Prevents auto-lock while light is active")
                        .font(.system(size: 12))
                        .foregroundColor(Color.white.opacity(0.6))
                }
            }
            .tint(.accentColor)
            .padding(12)
            .innerBox()

            HStack {
                Text("Rear LED Torch Hardware")
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.7))
                Spacer()
                Text(engine.hasHardwareTorch ? "Available (AVFoundation)" : "Simulator / Unavailable")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(engine.hasHardwareTorch ? .green : .orange)
            }
            .padding(12)
            .innerBox()
        }
    }
}

// MARK: - Instant Zero-Latency Hold-to-Flash Button
private struct HoldFlashButton: View {
    @EnvironmentObject private var engine: FlashlightEngine
    @GestureState private var isPressed = false

    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: "bolt.fill")
                .font(.system(size: 15, weight: .semibold))
            Text("Hold Flash")
                .font(.system(size: 12, weight: .semibold))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 11)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isPressed ? Color.accentColor : Color(red: 0.11, green: 0.125, blue: 0.165))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isPressed ? Color.accentColor : Color.white.opacity(0.1), lineWidth: 1)
        )
        .foregroundColor(isPressed ? Color.currentDark : .white)
        .gesture(
            DragGesture(minimumDistance: 0)
                .updating($isPressed) { _, state, _ in
                    state = true
                }
                .onChanged { _ in
                    engine.setMomentary(true)
                }
                .onEnded { _ in
                    engine.setMomentary(false)
                }
        )
        .onChange(of: isPressed) { pressed in
            if !pressed {
                engine.setMomentary(false)
            }
        }
    }
}

// MARK: - Full-Screen Diffuser Lamp Overlay (boosts real iPhone screen brightness to 100%)
private struct ScreenLampOverlay: View {
    @EnvironmentObject private var engine: FlashlightEngine

    var body: some View {
        let eff = engine.isActive ? max(0.0, min(1.0, engine.currentLevel * engine.brightness)) : 0.0
        let c = engine.currentColor

        ZStack(alignment: .bottom) {
            Color(red: c.r * eff, green: c.g * eff, blue: c.b * eff)
                .ignoresSafeArea()
                .onTapGesture(count: 2) {
                    engine.closeScreenLamp()
                }
                .onTapGesture(count: 1) {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        engine.isLampHudVisible.toggle()
                    }
                }

            if engine.isLampHudVisible {
                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(engine.isActive ? engine.pattern.name.uppercased() : "OFF") · \(engine.activeModeLabel.uppercased()) · \(Int((eff * 100).rounded()))%")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            Text("Tap to hide · Double-tap to exit")
                                .font(.system(size: 12))
                                .foregroundColor(Color.white.opacity(0.72))
                        }
                        Spacer(minLength: 6)
                    }

                    HStack(spacing: 8) {
                        Button("Pattern") {
                            engine.cycleLampPattern()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.16)))
                        .foregroundColor(.white)
                        .font(.system(size: 12, weight: .semibold))

                        Button(engine.isOn ? "Turn Off" : "Turn On") {
                            engine.togglePower()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.16)))
                        .foregroundColor(.white)
                        .font(.system(size: 12, weight: .semibold))

                        Button("Exit") {
                            engine.closeScreenLamp()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
                        .foregroundColor(Color.currentDark)
                        .font(.system(size: 12, weight: .bold))
                    }

                    Divider().background(Color.white.opacity(0.14))

                    HStack(spacing: 12) {
                        ForEach(LightMode.quickLampModes) { mode in
                            let active = engine.lightMode == mode
                            Button(action: { engine.selectLightMode(mode) }) {
                                Circle()
                                    .fill(mode.color)
                                    .frame(width: 34, height: 34)
                                    .overlay(
                                        Circle().stroke(Color.white.opacity(active ? 1.0 : 0.35), lineWidth: active ? 3 : 1.5)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.black.opacity(0.76)))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.16), lineWidth: 1))
                .padding(.horizontal, 16)
                .padding(.bottom, 22)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }
}

// MARK: - View Helpers
private extension Color {
    static let currentDark = Color(red: 0.055, green: 0.063, blue: 0.082)
}

private extension View {
    func cardSurface() -> some View {
        self
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color(red: 0.078, green: 0.090, blue: 0.122)))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.09), lineWidth: 1))
    }

    func innerBox() -> some View {
        self
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(red: 0.055, green: 0.063, blue: 0.086)))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.09), lineWidth: 1))
    }
}
