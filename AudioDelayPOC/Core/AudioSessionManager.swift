import AVFoundation

class AudioSessionManager {
    static let shared = AudioSessionManager()
    
    var currentCategory: AVAudioSession.Category = .playAndRecord
    var currentMode: AVAudioSession.Mode = .default
    var currentOptions: AVAudioSession.CategoryOptions = [.mixWithOthers, .allowBluetooth, .defaultToSpeaker]
    
    // Publishers
    var onSessionStateChanged: (() -> Void)?
    
    private init() {
        setupObservers()
    }
    
    func configureSession(category: AVAudioSession.Category, mode: AVAudioSession.Mode, options: AVAudioSession.CategoryOptions) throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(category, mode: mode, options: options)
        try session.setActive(true)
        
        self.currentCategory = category
        self.currentMode = mode
        self.currentOptions = options
        
        notifyStateChanged()
    }
    
    func refreshState() {
        notifyStateChanged()
    }
    
    // MARK: - Observers
    
    private func setupObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleRouteChange), name: AVAudioSession.routeChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleInterruption), name: AVAudioSession.interruptionNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleMediaServicesReset), name: AVAudioSession.mediaServicesWereResetNotification, object: nil)
    }
    
    @objc private func handleRouteChange(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue),
              let previousRoute = userInfo[AVAudioSessionRouteChangePreviousRouteKey] as? AVAudioSessionRouteDescription else {
            return
        }
        
        let currentRoute = AVAudioSession.sharedInstance().currentRoute
        RouteLogger.shared.logRouteChange(reason: reason, previousRoute: previousRoute, currentRoute: currentRoute)
        
        notifyStateChanged()
    }
    
    @objc private func handleInterruption(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }
        
        var options: AVAudioSession.InterruptionOptions = []
        if type == .ended, let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt {
            options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
        }
        
        RouteLogger.shared.logInterruption(type: type, options: options)
    }
    
    @objc private func handleMediaServicesReset() {
        RouteLogger.shared.logGeneral("Media Services Were Reset")
        try? configureSession(category: currentCategory, mode: currentMode, options: currentOptions)
    }
    
    private func notifyStateChanged() {
        DispatchQueue.main.async {
            self.onSessionStateChanged?()
        }
    }
}
