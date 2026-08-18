import AVFoundation

class AudioEngineManager {
    static let shared = AudioEngineManager()
    
    let engine = AVAudioEngine()
    let delayNode = AVAudioUnitDelay()
    
    var onLevelChanged: ((Float) -> Void)?
    
    var isRunning: Bool { return engine.isRunning }
    
    private init() {
        setupEngine()
    }
    
    private func setupEngine() {
        engine.attach(delayNode)
        
        let inputNode = engine.inputNode
        let outputNode = engine.mainMixerNode
        let format = inputNode.outputFormat(forBus: 0)
        
        engine.connect(inputNode, to: delayNode, format: format)
        engine.connect(delayNode, to: outputNode, format: format)
        
        // Initial setup
        delayNode.delayTime = 0
        delayNode.feedback = 0
        delayNode.lowPassCutoff = 15000
        delayNode.wetDryMix = 100 // 100% wet means we only hear delayed signal
        
        setupMetering(format: format)
    }
    
    private func setupMetering(format: AVAudioFormat) {
        let inputNode = engine.inputNode
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, time in
            guard let channelData = buffer.floatChannelData?[0] else { return }
            let frameLength = Int(buffer.frameLength)
            
            var sum: Float = 0
            for i in 0..<frameLength {
                let sample = channelData[i]
                sum += sample * sample
            }
            
            let rms = sqrt(sum / Float(frameLength))
            let db = 20 * log10(rms)
            
            DispatchQueue.main.async {
                self?.onLevelChanged?(max(-80.0, db)) // -80 is considered silent
            }
        }
    }
    
    func start() throws {
        try engine.start()
        RouteLogger.shared.logGeneral("Engine Started")
    }
    
    func stop() {
        engine.stop()
        RouteLogger.shared.logGeneral("Engine Stopped")
    }
    
    func setDelayTime(_ seconds: TimeInterval) {
        delayNode.delayTime = min(max(0, seconds), 12.0)
    }
}
