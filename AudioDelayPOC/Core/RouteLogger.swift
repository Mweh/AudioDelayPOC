import Foundation
import AVFoundation

class RouteLogger {
    static let shared = RouteLogger()
    
    // Publish log entries
    var onLogEntry: ((String) -> Void)?
    
    private let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss"
        return df
    }()
    
    private init() {}
    
    func logRouteChange(reason: AVAudioSession.RouteChangeReason, previousRoute: AVAudioSessionRouteDescription, currentRoute: AVAudioSessionRouteDescription) {
        let timestamp = dateFormatter.string(from: Date())
        let reasonStr = string(for: reason)
        let oldRouteStr = routeString(for: previousRoute)
        let newRouteStr = routeString(for: currentRoute)
        
        let session = AVAudioSession.sharedInstance()
        let category = session.category.rawValue
        let mode = session.mode.rawValue
        
        let log = """
        [\(timestamp)] Route Changed
        Reason: \(reasonStr)
        Old: \(oldRouteStr)
        New: \(newRouteStr)
        Category: \(category) | Mode: \(mode)
        --------------------------------
        """
        
        DispatchQueue.main.async {
            self.onLogEntry?(log)
            print(log)
        }
    }
    
    func logInterruption(type: AVAudioSession.InterruptionType, options: AVAudioSession.InterruptionOptions) {
        let timestamp = dateFormatter.string(from: Date())
        var typeStr = "Unknown"
        if type == .began { typeStr = "Began" }
        else if type == .ended { typeStr = "Ended" }
        
        var optionsStr = "None"
        if options.contains(.shouldResume) {
            optionsStr = "Should Resume"
        }
        
        let log = """
        [\(timestamp)] Interruption \(typeStr)
        Options: \(optionsStr)
        --------------------------------
        """
        
        DispatchQueue.main.async {
            self.onLogEntry?(log)
            print(log)
        }
    }
    
    func logGeneral(_ message: String) {
        let timestamp = dateFormatter.string(from: Date())
        let log = """
        [\(timestamp)] \(message)
        --------------------------------
        """
        DispatchQueue.main.async {
            self.onLogEntry?(log)
            print(log)
        }
    }
    
    // MARK: - Helpers
    
    private func string(for reason: AVAudioSession.RouteChangeReason) -> String {
        switch reason {
        case .unknown: return "Unknown"
        case .newDeviceAvailable: return "NewDeviceAvailable"
        case .oldDeviceUnavailable: return "OldDeviceUnavailable"
        case .categoryChange: return "CategoryChange"
        case .override: return "Override"
        case .wakeFromSleep: return "WakeFromSleep"
        case .noSuitableRouteForCategory: return "NoSuitableRouteForCategory"
        case .routeConfigurationChange: return "RouteConfigurationChange"
        @unknown default: return "Unknown (\(reason.rawValue))"
        }
    }
    
    private func routeString(for route: AVAudioSessionRouteDescription) -> String {
        let inputs = route.inputs.map { "\($0.portName) (\($0.portType.rawValue))" }.joined(separator: ", ")
        let outputs = route.outputs.map { "\($0.portName) (\($0.portType.rawValue))" }.joined(separator: ", ")
        let inStr = inputs.isEmpty ? "None" : inputs
        let outStr = outputs.isEmpty ? "None" : outputs
        return "In: [\(inStr)] | Out: [\(outStr)]"
    }
}
