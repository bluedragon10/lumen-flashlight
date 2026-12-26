import AVFoundation
import Foundation

/// Lightweight, zero-asset sine wave tone generator synchronized to Morse, SOS, and custom patterns.
/// Uses a smooth gain envelope inside the render callback to eliminate speaker clicks.
final class SignalAudioEngine {
    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private var isStarted = false

    private let lock = NSLock()
    private var _targetAmplitude: Float = 0.0
    private var currentAmplitude: Float = 0.0
    private var phase: Double = 0.0
    private var sampleRate: Double = 44100.0
    private let frequency: Double = 680.0

    func setToneActive(_ active: Bool, enabled: Bool) {
        let shouldPlay = active && enabled
        if shouldPlay && !isStarted {
            startEngine()
        }
        lock.lock()
        _targetAmplitude = shouldPlay ? 0.16 : 0.0
        lock.unlock()
    }

    func stop() {
        lock.lock()
        _targetAmplitude = 0.0
        lock.unlock()
        if isStarted {
            engine.stop()
            isStarted = false
        }
    }

    private func startEngine() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            return
        }

        let format = engine.outputNode.outputFormat(forBus: 0)
        sampleRate = format.sampleRate > 0 ? format.sampleRate : 44100.0

        if sourceNode == nil {
            guard let monoFormat = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else {
                return
            }
            let twoPi = 2.0 * Double.pi
            let node = AVAudioSourceNode(format: monoFormat) { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
                guard let self else { return noErr }
                let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
                guard let buffer = ablPointer.first,
                      let data = buffer.mData?.assumingMemoryBound(to: Float.self) else {
                    return noErr
                }

                self.lock.lock()
                let target = self._targetAmplitude
                self.lock.unlock()

                let phaseStep = twoPi * self.frequency / self.sampleRate
                let coeff: Float = target > self.currentAmplitude ? 0.008 : 0.005
                for frame in 0..<Int(frameCount) {
                    self.currentAmplitude += (target - self.currentAmplitude) * coeff
                    let sample = Float(sin(self.phase)) * self.currentAmplitude
                    data[frame] = sample
                    self.phase += phaseStep
                    if self.phase >= twoPi {
                        self.phase -= twoPi
                    }
                }
                return noErr
            }
            sourceNode = node
            engine.attach(node)
            engine.connect(node, to: engine.outputNode, format: monoFormat)
        }

        do {
            try engine.start()
            isStarted = true
        } catch {
            isStarted = false
        }
    }
}
