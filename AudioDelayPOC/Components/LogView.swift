import UIKit
import SnapKit

class LogView: UIView {
    private let textView = UITextView()
    private let titleLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupUI() {
        titleLabel.text = "Route Log"
        titleLabel.font = .systemFont(ofSize: 14, weight: .bold)
        
        textView.isEditable = false
        textView.font = UIFont(name: "Menlo", size: 10)
        textView.backgroundColor = .black
        textView.textColor = .green
        textView.layer.cornerRadius = 8
        textView.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        
        let stack = UIStackView(arrangedSubviews: [titleLabel, textView])
        stack.axis = .vertical
        stack.spacing = 8
        
        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    func appendLog(_ text: String) {
        let currentText = textView.text ?? ""
        textView.text = currentText + text + "\n"
        
        let range = NSRange(location: textView.text.count - 1, length: 1)
        textView.scrollRangeToVisible(range)
    }
}
