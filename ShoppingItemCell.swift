import UIKit

protocol ShoppingItemCellDelegate: AnyObject {
    func didChangeQuantity(for item: ShoppingItem, newQuantity: Int)
}

class ShoppingItemCell: UITableViewCell {
    
    // MARK: - Properties
    weak var delegate: ShoppingItemCellDelegate?
    private var item: ShoppingItem?
    
    // MARK: - UI Components
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let categoryLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        label.textColor = .systemGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let quantityLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .systemBlue
        label.textAlignment = .center
        label.minimumScaleFactor = 0.5
        label.adjustsFontSizeToFitWidth = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let quantityStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        stack.distribution = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let mainStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        stack.alignment = .center
        stack.distribution = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let categoryColorView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4
        view.translatesAutoresizingMaskIntoConstraints = false
        view.widthAnchor.constraint(equalToConstant: 8).isActive = true
        return view
    }()
    
    private let minusButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("-", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        button.setTitleColor(.white, for: .normal)
        button.setTitleColor(.white.withAlphaComponent(0.5), for: .disabled)
        button.backgroundColor = .systemRed
        button.layer.cornerRadius = 15
        button.widthAnchor.constraint(equalToConstant: 30).isActive = true
        button.heightAnchor.constraint(equalToConstant: 30).isActive = true
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let plusButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("+", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemGreen
        button.layer.cornerRadius = 15
        button.widthAnchor.constraint(equalToConstant: 30).isActive = true
        button.heightAnchor.constraint(equalToConstant: 30).isActive = true
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    // MARK: - Initialization
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        setupActions()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    private func setupUI() {
        selectionStyle = .none
        
        // Настраиваем стек для количества
        quantityStackView.addArrangedSubview(minusButton)
        quantityStackView.addArrangedSubview(quantityLabel)
        quantityStackView.addArrangedSubview(plusButton)
        
        // Настраиваем стек для текста
        let textStack = UIStackView(arrangedSubviews: [nameLabel, categoryLabel])
        textStack.axis = .vertical
        textStack.spacing = 2
        textStack.distribution = .fill
        textStack.translatesAutoresizingMaskIntoConstraints = false
        
        // Основной стек
        mainStackView.addArrangedSubview(categoryColorView)
        mainStackView.addArrangedSubview(textStack)
        mainStackView.addArrangedSubview(quantityStackView)
        
        contentView.addSubview(mainStackView)
        
        // Констрейнты
        NSLayoutConstraint.activate([
            mainStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            mainStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            mainStackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            mainStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            
            quantityLabel.widthAnchor.constraint(equalToConstant: 30),
            categoryColorView.heightAnchor.constraint(equalToConstant: 20)
        ])
    }
    
    private func setupActions() {
        minusButton.addTarget(self, action: #selector(minusButtonTapped), for: .touchUpInside)
        plusButton.addTarget(self, action: #selector(plusButtonTapped), for: .touchUpInside)
    }
    
    // MARK: - Configuration
    func configure(with item: ShoppingItem) {
        self.item = item
        
        // Сбрасываем все атрибуты
        let plainString = NSAttributedString(string: item.name)
        nameLabel.attributedText = plainString
        
        categoryLabel.text = item.category
        quantityLabel.text = "\(item.quantity)"
        
        // Устанавливаем цвет категории
        setCategoryColor(for: item.category)
        
        // Обновляем внешний вид в зависимости от статуса
        updateAppearanceForCompletionStatus(item.isCompleted)
        
        // Обновляем состояние кнопок
        updateButtonsState(for: item.quantity)
    }
    
    private func setCategoryColor(for categoryName: String) {
        let color = CategoryInfo.colorForCategoryName(categoryName)
        categoryColorView.backgroundColor = color
    }
    
    private func updateAppearanceForCompletionStatus(_ isCompleted: Bool) {
        if isCompleted {
            let attributedString = NSAttributedString(
                string: nameLabel.text ?? "",
                attributes: [
                    .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                    .foregroundColor: UIColor.systemGray
                ]
            )
            nameLabel.attributedText = attributedString
            categoryLabel.textColor = .systemGray
            quantityLabel.textColor = .systemGray
            contentView.alpha = 0.6
        } else {
            nameLabel.textColor = .label
            categoryLabel.textColor = .systemGray
            quantityLabel.textColor = .systemBlue
            contentView.alpha = 1.0
        }
    }
    
    private func updateButtonsState(for quantity: Int) {
        // Минус доступен только если количество > 1
        minusButton.isEnabled = quantity > 1
        minusButton.backgroundColor = quantity > 1 ? .systemRed : .systemRed.withAlphaComponent(0.5)
        
        // Плюс доступен только если количество < 99
        plusButton.isEnabled = quantity < 99
        plusButton.backgroundColor = quantity < 99 ? .systemGreen : .systemGreen.withAlphaComponent(0.5)
    }
    
    // MARK: - Actions
    @objc private func minusButtonTapped() {
        guard let item = item, item.quantity > 1 else { return }
        let newQuantity = item.quantity - 1
        quantityLabel.text = "\(newQuantity)"
        updateButtonsState(for: newQuantity)
        delegate?.didChangeQuantity(for: item, newQuantity: newQuantity)
    }
    
    @objc private func plusButtonTapped() {
        guard let item = item, item.quantity < 99 else { return }
        let newQuantity = item.quantity + 1
        quantityLabel.text = "\(newQuantity)"
        updateButtonsState(for: newQuantity)
        delegate?.didChangeQuantity(for: item, newQuantity: newQuantity)
    }
}
