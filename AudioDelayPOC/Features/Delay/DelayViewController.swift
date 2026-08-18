import UIKit
import SnapKit
import AVFoundation

class DelayViewController: UIViewController {
    
    private let viewModel = DelayViewModel()
    
    private let statusView = RouteStatusView()
    private let deviceInfoView = DeviceInfoView()
    private let delaySliderView = DelaySliderView()
    private let meterView = AudioMeterView()
    private let logView = LogView()
    
    private let toggleButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Start Listening", for: .normal)
        btn.titleLabel?.font = .boldSystemFont(ofSize: 20)
        btn.backgroundColor = .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 12
        return btn
    }()
    
    private let optionsButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "gearshape.fill"), for: .normal)
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
        
        viewModel.setupInitialSession()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "AudioDelay POC"
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: optionsButton)
        optionsButton.addTarget(self, action: #selector(showOptions), for: .touchUpInside)
        
        let stack = UIStackView(arrangedSubviews: [statusView, deviceInfoView, meterView, delaySliderView, toggleButton, logView])
        stack.axis = .vertical
        stack.spacing = 16
        stack.setCustomSpacing(24, after: meterView)
        stack.setCustomSpacing(24, after: delaySliderView)
        
        view.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
        }
        
        toggleButton.snp.makeConstraints { make in
            make.height.equalTo(50)
        }
        
        meterView.snp.makeConstraints { make in
            make.height.equalTo(20)
        }
        
        toggleButton.addTarget(self, action: #selector(toggleTapped), for: .touchUpInside)
        
        delaySliderView.onValueChanged = { [weak self] value in
            self?.viewModel.updateDelayTime(Double(value))
        }
    }
    
    private func bindViewModel() {
        viewModel.onStateUpdated = { [weak self] in
            self?.updateUI()
        }
        
        viewModel.onPermissionUpdated = { [weak self] in
            self?.updateUI()
        }
        
        viewModel.onLogEntry = { [weak self] log in
            self?.logView.appendLog(log)
        }
        
        viewModel.onLevelUpdated = { [weak self] level in
            self?.meterView.updateLevel(level)
        }
        
        updateUI()
    }
    
    private func updateUI() {
        let isRunning = viewModel.isEngineRunning
        toggleButton.setTitle(isRunning ? "Stop" : "Start Listening", for: .normal)
        toggleButton.backgroundColor = isRunning ? .systemRed : .systemBlue
        
        statusView.update(route: viewModel.currentRouteString, category: viewModel.sessionCategory, mode: viewModel.sessionMode, options: viewModel.sessionOptions)
        deviceInfoView.update(sampleRate: viewModel.currentSampleRate, bufferDuration: viewModel.currentBufferDuration, micGranted: viewModel.isMicGranted)
    }
    
    @objc private func toggleTapped() {
        viewModel.requestPermissionAndStart()
    }
    
    @objc private func showOptions() {
        let ac = UIAlertController(title: "Session Configuration", message: "Select a configuration to test", preferredStyle: .actionSheet)
        
        ac.addAction(UIAlertAction(title: "Play & Record + Mix + BT", style: .default, handler: { _ in
            self.viewModel.applyConfiguration(category: .playAndRecord, mode: .default, options: [.mixWithOthers, .allowBluetooth, .defaultToSpeaker])
        }))
        
        ac.addAction(UIAlertAction(title: "Play & Record + BT A2DP", style: .default, handler: { _ in
            self.viewModel.applyConfiguration(category: .playAndRecord, mode: .default, options: [.allowBluetoothA2DP, .defaultToSpeaker])
        }))
        
        ac.addAction(UIAlertAction(title: "Voice Chat (HFP)", style: .default, handler: { _ in
            self.viewModel.applyConfiguration(category: .playAndRecord, mode: .voiceChat, options: [.allowBluetooth])
        }))
        
        ac.addAction(UIAlertAction(title: "Playback Only", style: .default, handler: { _ in
            self.viewModel.applyConfiguration(category: .playback, mode: .default, options: [])
        }))
        
        ac.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(ac, animated: true)
    }
}
