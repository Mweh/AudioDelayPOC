import UIKit
import SnapKit

class RouteStatusView: UIView {
    
    private let titleLabel = UILabel()
    private let routeLabel = UILabel()
    private let sessionInfoLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupUI() {
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 8
        
        titleLabel.font = .boldSystemFont(ofSize: 14)
        titleLabel.text = "Current Audio Route"
        
        routeLabel.font = .systemFont(ofSize: 16, weight: .medium)
        routeLabel.numberOfLines = 0
        
        sessionInfoLabel.font = .systemFont(ofSize: 12)
        sessionInfoLabel.textColor = .secondaryLabel
        sessionInfoLabel.numberOfLines = 0
        
        let stack = UIStackView(arrangedSubviews: [titleLabel, routeLabel, sessionInfoLabel])
        stack.axis = .vertical
        stack.spacing = 4
        
        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(12)
        }
    }
    
    func update(route: String, category: String, mode: String, options: String) {
        routeLabel.text = route
        sessionInfoLabel.text = "Category: \(category)\nMode: \(mode)\nOptions: \(options)"
    }
}
