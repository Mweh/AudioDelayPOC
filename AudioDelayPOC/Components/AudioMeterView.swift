import UIKit
import SnapKit

class AudioMeterView: UIView {
    private let bar = UIView()
    private let bgBar = UIView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupUI() {
        bgBar.backgroundColor = .systemGray5
        bgBar.layer.cornerRadius = 4
        
        bar.backgroundColor = .systemGreen
        bar.layer.cornerRadius = 4
        
        addSubview(bgBar)
        bgBar.addSubview(bar)
        
        bgBar.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(12)
        }
        
        bar.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(0) // Initial 0%
        }
    }
    
    func updateLevel(_ db: Float) {
        // Map -80...0 dB to 0...1 multiplier
        let minDb: Float = -80
        let maxDb: Float = 0
        let clamped = max(minDb, min(maxDb, db))
        let percentage = (clamped - minDb) / (maxDb - minDb)
        
        UIView.animate(withDuration: 0.1) {
            self.bar.snp.remakeConstraints { make in
                make.leading.top.bottom.equalToSuperview()
                make.width.equalToSuperview().multipliedBy(percentage)
            }
            self.layoutIfNeeded()
        }
        
        if percentage > 0.8 {
            bar.backgroundColor = .systemRed
        } else if percentage > 0.5 {
            bar.backgroundColor = .systemYellow
        } else {
            bar.backgroundColor = .systemGreen
        }
    }
}
