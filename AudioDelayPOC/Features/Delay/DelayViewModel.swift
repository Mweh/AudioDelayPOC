import Foundation
import AVFoundation

class DelayViewModel {
    
    var onLogEntry: ((String) -> Void)?
    var onStateUpdated: (() -> Void)?
    var onLevelUpdated: ((Float) -> Void)?
    var onPermissionUpdated: (() -> Void)?
    
    init() {
        RouteLogger.shared.onLogEntry = { [weak self] log in
            self?.onLogEntry?(log)
        }
        
        AudioSessionManager.shared.onSessionStateChanged = { [weak self] in
            self?.onStateUpdated?()
        }
        
        AudioEngineManager.shared.onLevelChanged = { [weak self] level in
            self?.onLevelUpdated?(level)
        }
    }
    
    var isEngineRunning: Bool {
        return AudioEngineManager.shared.isRunning
    }
    
    var isMicGranted: Bool {
        return PermissionManager.shared.isMicrophoneGranted
    }
    
    var sessionCategory: String {
        return AudioSessionManager.shared.currentCategory.rawValue
    }
    
    var sessionMode: String {
        return AudioSessionManager.shared.currentMode.rawValue
    }
    
    var sessionOptions: String {
        let opts = AudioSessionManager.shared.currentOptions
        var str = [] as [String]
        if opts.contains(.mixWithOthers) { str.append("mixWithOthers") }
        if opts.contains(.allowBluetooth) { str.append("allowBluetooth") }
        if opts.contains(.allowBluetoothA2DP) { str.append("allowBluetoothA2DP") }
        if opts.contains(.defaultToSpeaker) { str.append("defaultToSpeaker") }
        if opts.contains(.allowAirPlay) { str.append("allowAirPlay") }
        return str.joined(separator: ", ")
    }
    
    var currentSampleRate: String {
        return "\(AVAudioSession.sharedInstance().sampleRate) Hz"
    }
    
    var currentBufferDuration: String {
        return String(format: "%.3f s", AVAudioSession.sharedInstance().ioBufferDuration)
    }
    
    var currentRouteString: String {
        let route = AVAudioSession.sharedInstance().currentRoute
        let outputs = route.outputs.map { "\($0.portName) (\($0.portType.rawValue))" }.joined(separator: ", ")
        return outputs.isEmpty ? "None" : outputs
    }
    
    func requestPermissionAndStart() {
        PermissionManager.shared.requestMicrophonePermission { [weak self] granted in
            self?.onPermissionUpdated?()
            if granted {
                self?.toggleEngine()
            } else {
                RouteLogger.shared.logGeneral("Microphone permission denied.")
            }
        }
    }
    
    func toggleEngine() {
        if isEngineRunning {
            AudioEngineManager.shared.stop()
        } else {
            do {
                try AudioEngineManager.shared.start()
            } catch {
                RouteLogger.shared.logGeneral("Engine start failed: \(error.localizedDescription)")
            }
        }
        onStateUpdated?()
    }
    
    func updateDelayTime(_ seconds: Double) {
        AudioEngineManager.shared.setDelayTime(seconds)
    }
    
    func setupInitialSession() {
        try? AudioSessionManager.shared.configureSession(
            category: .playAndRecord,
            mode: .default,
            options: [.mixWithOthers, .allowBluetooth, .defaultToSpeaker]
        )
    }
    
    // Config toggles
    func applyConfiguration(category: AVAudioSession.Category, mode: AVAudioSession.Mode, options: AVAudioSession.CategoryOptions) {
        do {
            try AudioSessionManager.shared.configureSession(category: category, mode: mode, options: options)
        } catch {
            RouteLogger.shared.logGeneral("Failed to apply configuration: \(error.localizedDescription)")
        }
    }
}
