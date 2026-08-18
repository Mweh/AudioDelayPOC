import UIKit
import SnapKit

class DelaySliderView: UIView {
    var onValueChanged: ((Float) -> Void)?
    
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()
    private let slider = UISlider()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupUI() {
        titleLabel.font = .systemFont(ofSize: 14, weight: .medium)
        titleLabel.text = "Delay"
        
        valueLabel.font = .systemFont(ofSize: 14)
        valueLabel.text = "0.0s"
        valueLabel.textAlignment = .right
        
        slider.minimumValue = 0
        slider.maximumValue = 12
        slider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)
        
        let topStack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        topStack.axis = .horizontal
        topStack.distribution = .equalSpacing
        
        let stack = UIStackView(arrangedSubviews: [topStack, slider])
        stack.axis = .vertical
        stack.spacing = 8
        
        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    @objc private func sliderChanged() {
        let value = slider.value
        valueLabel.text = String(format: "%.1fs", value)
        onValueChanged?(value)
    }
}
