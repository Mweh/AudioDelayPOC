import AVFoundation

class PermissionManager {
    static let shared = PermissionManager()
    
    private init() {}
    
    var isMicrophoneGranted: Bool {
        return AVAudioSession.sharedInstance().recordPermission == .granted
    }
    
    func requestMicrophonePermission(completion: @escaping (Bool) -> Void) {
        let session = AVAudioSession.sharedInstance()
        switch session.recordPermission {
        case .granted:
            completion(true)
        case .denied:
            completion(false)
        case .undetermined:
            session.requestRecordPermission { granted in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        @unknown default:
            completion(false)
        }
    }
}
