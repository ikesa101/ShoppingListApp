import UIKit

protocol AvailableItemsViewControllerDelegate: AnyObject {
    func didUpdateAvailableItems(_ items: [String])
}

class AvailableItemsViewController: UIViewController {
    
    weak var delegate: AvailableItemsViewControllerDelegate?
    
    private var availableItems: [String]
    
    private let tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    init(availableItems: [String]) {
        self.availableItems = availableItems
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        title = "Доступные товары"
        view.backgroundColor = .systemGroupedBackground
        
        view.addSubview(tableView)
        
        tableView.delegate = self
        tableView.dataSource = self
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addItemTapped)
        )
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    @objc private func addItemTapped() {
        let alert = UIAlertController(title: "Добавить товар", message: "Введите название товара", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "Название товара"
        }
        
        alert.addAction(UIAlertAction(title: "Добавить", style: .default, handler: { _ in
            guard let text = alert.textFields?.first?.text, !text.isEmpty else { return }
            
            if !self.availableItems.contains(text) {
                self.availableItems.append(text)
                self.tableView.reloadData()
                self.delegate?.didUpdateAvailableItems(self.availableItems)
            }
        }))
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        present(alert, animated: true)
    }
}

extension AvailableItemsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return availableItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = availableItems[indexPath.row]
        return cell
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Удалить") { _, _, completion in
            self.availableItems.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
            self.delegate?.didUpdateAvailableItems(self.availableItems)
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}
