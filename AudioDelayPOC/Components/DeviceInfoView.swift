import UIKit
import SnapKit

class DeviceInfoView: UIView {
    private let srLabel = UILabel()
    private let bufferLabel = UILabel()
    private let permLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupUI() {
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 8
        
        let font = UIFont.systemFont(ofSize: 12)
        srLabel.font = font
        bufferLabel.font = font
        permLabel.font = font
        
        let stack = UIStackView(arrangedSubviews: [srLabel, bufferLabel, permLabel])
        stack.axis = .vertical
        stack.spacing = 2
        
        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(12)
        }
    }
    
    func update(sampleRate: String, bufferDuration: String, micGranted: Bool) {
        srLabel.text = "Sample Rate: \(sampleRate)"
        bufferLabel.text = "Buffer Duration: \(bufferDuration)"
        permLabel.text = "Mic Permission: \(micGranted ? "Granted" : "Pending/Denied")"
        permLabel.textColor = micGranted ? .systemGreen : .systemRed
    }
}
