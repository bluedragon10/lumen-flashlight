import SwiftUI
import UIKit

enum OutputMode: String, CaseIterable, Identifiable, Codable {
    case auto
    case led
    case screen
    case both

    var id: String { rawValue }

    var title: String {
        switch self {
        case .auto: return "Auto"
        case .led: return "LED"
        case .screen: return "Screen"
        case .both: return "Both"
        }
    }
}

enum LightPattern: String, CaseIterable, Identifiable, Codable {
    case steady
    case strobe
    case sos
    case beacon
    case breathe
    case candle
    case emergency
    case heartbeat
    case morse
    case custom

    var id: String { rawValue }

    var name: String {
        switch self {
        case .steady: return "Steady"
        case .strobe: return "Strobe"
        case .sos: return "SOS"
        case .beacon: return "Beacon"
        case .breathe: return "Breathe"
        case .candle: return "Candle"
        case .emergency: return "Emergency"
        case .heartbeat: return "Heartbeat"
        case .morse: return "Morse"
        case .custom: return "Custom"
        }
    }

    var subtitle: String {
        switch self {
        case .steady: return "Continuous beam"
        case .strobe: return "Adjustable Hz flash"
        case .sos: return "Morse ··· ─── ···"
        case .beacon: return "Double marine pulse"
        case .breathe: return "Smooth LED dimming"
        case .candle: return "Organic warm flicker"
        case .emergency: return "Red / blue burst"
        case .heartbeat: return "Lub-dub LED pulse"
        case .morse: return "Custom text signal"
        case .custom: return "16-step sequence"
        }
    }

    var systemImage: String {
        switch self {
        case .steady: return "sun.max.fill"
        case .strobe: return "bolt.fill"
        case .sos: return "exclamationmark.shield.fill"
        case .beacon: return "dot.radiowaves.left.and.right"
        case .breathe: return "waveform.path"
        case .candle: return "flame.fill"
        case .emergency: return "light.beacon.max.fill"
        case .heartbeat: return "heart.fill"
        case .morse: return "ellipsis.rectangle.fill"
        case .custom: return "square.grid.2x2.fill"
        }
    }

    var isFlashingAlert: Bool {
        self == .strobe || self == .emergency
    }

    static let quickLampPatterns: [LightPattern] = [
        .steady, .breathe, .candle, .beacon, .sos, .heartbeat
    ]
}

enum LightMode: String, CaseIterable, Identifiable, Codable {
    case white
    case warm
    case candle
    case red
    case amber
    case blue
    case green
    case custom

    var id: String { rawValue }

    var name: String {
        switch self {
        case .white: return "Pure White"
        case .warm: return "Warm Lamp"
        case .candle: return "Amber Glow"
        case .red: return "Night Red"
        case .amber: return "Hazard"
        case .blue: return "Ocean Blue"
        case .green: return "Trail Green"
        case .custom: return "Custom"
        }
    }

    var subtitle: String {
        switch self {
        case .white: return "6500K"
        case .warm: return "3200K"
        case .candle: return "2000K"
        case .red: return "Night vision"
        case .amber: return "Fog signal"
        case .blue: return "Calm wash"
        case .green: return "Map reading"
        case .custom: return "Any tint"
        }
    }

    var presetRGB: (r: Double, g: Double, b: Double) {
        switch self {
        case .white: return (0.973, 0.980, 0.988)
        case .warm: return (1.000, 0.851, 0.659)
        case .candle: return (1.000, 0.580, 0.180)
        case .red: return (0.863, 0.149, 0.149)
        case .amber: return (0.961, 0.620, 0.043)
        case .blue: return (0.231, 0.510, 0.965)
        case .green: return (0.133, 0.773, 0.369)
        case .custom: return (1.000, 0.478, 0.200)
        }
    }

    var color: Color {
        let c = presetRGB
        return Color(red: c.r, green: c.g, blue: c.b)
    }

    static let quickLampModes: [LightMode] = [
        .white, .warm, .red, .amber, .blue, .green
    ]
}

struct RGBColor: Codable, Equatable {
    var r: Double
    var g: Double
    var b: Double

    var swiftUIColor: Color {
        Color(red: r, green: g, blue: b)
    }

    var hexString: String {
        let ri = Int(max(0, min(255, (r * 255).rounded())))
        let gi = Int(max(0, min(255, (g * 255).rounded())))
        let bi = Int(max(0, min(255, (b * 255).rounded())))
        return String(format: "#%02X%02X%02X", ri, gi, bi)
    }

    var luminance: Double {
        0.299 * r + 0.587 * g + 0.114 * b
    }

    static func fromKelvin(_ kelvin: Double) -> RGBColor {
        let temp = max(1500.0, min(10000.0, kelvin)) / 100.0
        let r: Double
        let g: Double
        let b: Double
        if temp <= 66.0 {
            r = 255.0
            g = 99.4708025861 * log(temp) - 161.1195681661
            b = temp <= 19.0 ? 0.0 : 138.5177312231 * log(temp - 10.0) - 305.0447927307
        } else {
            r = 329.698727446 * pow(temp - 60.0, -0.1332047592)
            g = 288.1221695283 * pow(temp - 60.0, -0.0755148492)
            b = 255.0
        }
        return RGBColor(
            r: max(0.0, min(255.0, r)) / 255.0,
            g: max(0.0, min(255.0, g)) / 255.0,
            b: max(0.0, min(255.0, b)) / 255.0
        )
    }

    static func fromColor(_ color: Color) -> RGBColor {
        let uiColor = UIColor(color)
        var r: CGFloat = 1.0
        var g: CGFloat = 0.48
        var b: CGFloat = 0.2
        var a: CGFloat = 1.0
        if uiColor.getRed(&r, green: &g, blue: &b, alpha: &a) {
            return RGBColor(r: Double(r), g: Double(g), b: Double(b))
        }
        if let cg = uiColor.cgColor.converted(
            to: CGColorSpace(name: CGColorSpace.sRGB)!,
            intent: .defaultIntent,
            options: nil
        ), let comps = cg.components, comps.count >= 3 {
            return RGBColor(r: Double(comps[0]), g: Double(comps[1]), b: Double(comps[2]))
        }
        return RGBColor(r: 1.0, g: 0.478, b: 0.2)
    }
}

struct CustomPatternPreset: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String
    var steps: [Bool]
    var stepMs: Double

    static let doubleTapSteps: [Bool] = [
        true, false, true, false, false, false, false, false,
        true, false, true, false, false, false, false, false
    ]
    static let accelerateSteps: [Bool] = [
        true, false, false, false, true, false, false, true,
        false, true, false, true, true, true, false, false
    ]
    static let tripleBurstSteps: [Bool] = [
        true, false, true, false, true, false, false, false,
        false, false, false, false, false, false, false, false
    ]
}

struct SignalSample {
    var level: Double          // 0.0 ... 1.0
    var ledActive: Bool        // discrete pulse gate for audio/status
    var colorOverride: RGBColor?
    var statusLabel: String
    var activeMorseCharIndex: Int?
    var activeStepIndex: Int?
}

struct WavePoint: Identifiable {
    let id: Int
    let level: Double
    let color: RGBColor
}

struct MorseEvent {
    let startUnit: Double
    let endUnit: Double
    let characterIndex: Int
    let character: Character
    let symbol: Character
}

struct MorseCharEntry: Identifiable {
    let id: Int
    let character: Character
    let displayCode: String
    let startUnit: Double
    let endUnit: Double
}

struct CompiledMorse {
    let events: [MorseEvent]
    let chars: [MorseCharEntry]
    let totalUnits: Double

    static let alphabet: [Character: String] = [
        "A": ".-", "B": "-...", "C": "-.-.", "D": "-..", "E": ".", "F": "..-.",
        "G": "--.", "H": "....", "I": "..", "J": ".---", "K": "-.-", "L": ".-..",
        "M": "--", "N": "-.", "O": "---", "P": ".--.", "Q": "--.-", "R": ".-.",
        "S": "...", "T": "-", "U": "..-", "V": "...-", "W": ".--", "X": "-..-",
        "Y": "-.--", "Z": "--..",
        "0": "-----", "1": ".----", "2": "..---", "3": "...--", "4": "....-",
        "5": ".....", "6": "-....", "7": "--...", "8": "---..", "9": "----.",
        ".": ".-.-.-", ",": "--..--", "?": "..--..", "/": "-..-.",
        "-": "-....-", "@": ".--.-."
    ]

    static func compile(_ raw: String) -> CompiledMorse {
        let filtered = raw.uppercased().filter { $0 == " " || alphabet[$0] != nil }
        let trimmed = filtered.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            return CompiledMorse(events: [], chars: [], totalUnits: 1.0)
        }

        var events: [MorseEvent] = []
        var chars: [MorseCharEntry] = []
        var cursor: Double = 0.0

        for (index, ch) in trimmed.enumerated() {
            if ch == " " {
                chars.append(MorseCharEntry(
                    id: index,
                    character: " ",
                    displayCode: "",
                    startUnit: cursor,
                    endUnit: cursor + 4.0
                ))
                cursor += 4.0
                continue
            }
            guard let code = alphabet[ch] else { continue }
            let start = cursor
            let symbols = Array(code)
            for (sIdx, sym) in symbols.enumerated() {
                let dur: Double = (sym == "-") ? 3.0 : 1.0
                events.append(MorseEvent(
                    startUnit: cursor,
                    endUnit: cursor + dur,
                    characterIndex: chars.count,
                    character: ch,
                    symbol: sym
                ))
                cursor += dur
                if sIdx < symbols.count - 1 {
                    cursor += 1.0
                }
            }
            let pretty = code.replacingOccurrences(of: ".", with: "·")
                .replacingOccurrences(of: "-", with: "—")
            chars.append(MorseCharEntry(
                id: index,
                character: ch,
                displayCode: pretty,
                startUnit: start,
                endUnit: cursor
            ))
            cursor += 3.0
        }
        cursor += 4.0
        return CompiledMorse(events: events, chars: chars, totalUnits: max(1.0, cursor))
    }

    func evaluate(elapsedSeconds: Double, wpm: Double, prefix: String) -> SignalSample {
        guard !events.isEmpty else {
            return SignalSample(
                level: 0.15,
                ledActive: false,
                colorOverride: nil,
                statusLabel: "NO TEXT",
                activeMorseCharIndex: nil,
                activeStepIndex: nil
            )
        }
        let unitSec = 1.2 / max(4.0, wpm)
        let totalSec = totalUnits * unitSec
        let unitPos = elapsedSeconds.truncatingRemainder(dividingBy: totalSec) / unitSec

        let hit = events.first { unitPos >= $0.startUnit && unitPos < $0.endUnit }
        let activeCharIdx = chars.firstIndex { unitPos >= $0.startUnit && unitPos < $0.endUnit }

        let label: String
        if let ev = hit {
            let symGlyph = ev.symbol == "-" ? "—" : "·"
            label = "\(prefix) · \(ev.character) [\(symGlyph)]"
        } else {
            label = "\(prefix) · GAP"
        }

        return SignalSample(
            level: hit != nil ? 1.0 : 0.0,
            ledActive: hit != nil,
            colorOverride: nil,
            statusLabel: label,
            activeMorseCharIndex: activeCharIdx,
            activeStepIndex: nil
        )
    }
}
