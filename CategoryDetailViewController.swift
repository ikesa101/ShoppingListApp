import UIKit

class CategoryDetailViewController: UIViewController {
    
    private let categoryName: String
    private var items: [ShoppingItem] = []
    private let tableView = UITableView()
    private var allItems: [ShoppingItem] = []
    private var availableItems: [String] = []
    
    init(categoryName: String, items: [ShoppingItem]) {
        self.categoryName = categoryName
        self.items = items
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadAllData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadItemsForCategory()
    }
    
    private func setupUI() {
        title = categoryName
        view.backgroundColor = .systemBackground
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        
        // Кнопка добавления товара в категорию
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(addItemToCategory)
        )
    }
    
    private func loadAllData() {
        // Загружаем все товары
        guard let data = UserDefaults.standard.data(forKey: "shoppingItems") else { return }
        do {
            allItems = try JSONDecoder().decode([ShoppingItem].self, from: data)
            loadItemsForCategory()
        } catch {
            print("Ошибка загрузки товаров: \(error)")
        }
        
        // Загружаем доступные товары
        if let items = UserDefaults.standard.stringArray(forKey: "availableItems") {
            availableItems = items
        }
    }
    
    private func loadItemsForCategory() {
        items = allItems.filter { $0.category == categoryName }
        tableView.reloadData()
    }
    
    private func saveAllData() {
        do {
            let data = try JSONEncoder().encode(allItems)
            UserDefaults.standard.set(data, forKey: "shoppingItems")
            
            // Также сохраняем доступные товары
            UserDefaults.standard.set(availableItems, forKey: "availableItems")
        } catch {
            print("Ошибка сохранения: \(error)")
        }
    }
    
    @objc private func addItemToCategory() {
        let alert = UIAlertController(title: "Добавить товар в категорию '\(categoryName)'", message: nil, preferredStyle: .actionSheet)
        
        // Получаем товары, которые еще не в этой категории
        let otherItems = allItems.filter { $0.category != categoryName }
        
        if otherItems.isEmpty {
            alert.message = "Все товары уже в этой категории"
        } else {
            // Группируем товары по их текущим категориям
            let groupedItems = Dictionary(grouping: otherItems) { $0.category }
            
            for (category, itemsInCategory) in groupedItems.sorted(by: { $0.key < $1.key }) {
                for item in itemsInCategory {
                    alert.addAction(UIAlertAction(title: "\(item.name) (из \(category))", style: .default) { _ in
                        self.moveItemToCategory(item: item)
                    })
                }
            }
        }
        
        // Добавить новый товар
        alert.addAction(UIAlertAction(title: "Новый товар...", style: .default) { _ in
            self.showAddNewItemAlert()
        })
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func moveItemToCategory(item: ShoppingItem) {
        if let index = allItems.firstIndex(where: { $0.id == item.id }) {
            allItems[index].category = categoryName
            saveAllData()
            loadItemsForCategory()
        }
    }
    
    private func showAddNewItemAlert() {
        let alert = UIAlertController(title: "Новый товар", message: "Введите название товара", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "Название товара"
            textField.autocapitalizationType = .sentences
        }
        
        let addAction = UIAlertAction(title: "Добавить", style: .default) { _ in
            guard let text = alert.textFields?.first?.text, !text.isEmpty else { return }
            
            // Добавляем товар в категорию
            let newItem = ShoppingItem(name: text, category: self.categoryName, quantity: 1)
            self.allItems.append(newItem)
            
            // Добавляем товар в список доступных товаров
            if !self.availableItems.contains(text) {
                self.availableItems.append(text)
            }
            
            self.saveAllData()
            self.loadItemsForCategory()
        }
        
        alert.addAction(addAction)
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        present(alert, animated: true)
    }
}

extension CategoryDetailViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let item = items[indexPath.row]
        
        cell.textLabel?.text = item.name
        cell.detailTextLabel?.text = "Количество: \(item.quantity)"
        
        if item.isCompleted {
            let attributedString = NSAttributedString(
                string: item.name,
                attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue]
            )
            cell.textLabel?.attributedText = attributedString
            cell.textLabel?.textColor = .systemGray
            cell.accessoryType = .checkmark
        } else {
            let plainString = NSAttributedString(string: item.name)
            cell.textLabel?.attributedText = plainString
            cell.textLabel?.textColor = .label
            cell.accessoryType = .none
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let item = items[indexPath.row]
        if let index = allItems.firstIndex(where: { $0.id == item.id }) {
            allItems[index].isCompleted.toggle()
            saveAllData()
            tableView.reloadRows(at: [indexPath], with: .automatic)
        }
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Удалить") { _, _, completionHandler in
            let item = self.items[indexPath.row]
            self.allItems.removeAll { $0.id == item.id }
            self.saveAllData()
            self.loadItemsForCategory()
            completionHandler(true)
        }
        
        deleteAction.backgroundColor = .systemRed
        
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
    
    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        let item = items[indexPath.row]
        
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { suggestedActions in
            let changeCategoryAction = UIAction(
                title: "Переместить в другую категорию",
                image: UIImage(systemName: "arrow.right.circle")
            ) { action in
                self.showMoveToOtherCategoryAlert(for: item)
            }
            
            return UIMenu(title: "", children: [changeCategoryAction])
        }
    }
    
    private func showMoveToOtherCategoryAlert(for item: ShoppingItem) {
        let alert = UIAlertController(
            title: "Переместить товар",
            message: "Товар: \(item.name)\nТекущая категория: \(item.category)",
            preferredStyle: .actionSheet
        )
        
        for categoryInfo in CategoryInfo.allCategories {
            if categoryInfo.name != categoryName {
                alert.addAction(UIAlertAction(title: categoryInfo.name, style: .default, handler: { _ in
                    if let index = self.allItems.firstIndex(where: { $0.id == item.id }) {
                        self.allItems[index].category = categoryInfo.name
                        self.saveAllData()
                        self.loadItemsForCategory()
                    }
                }))
            }
        }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
}
