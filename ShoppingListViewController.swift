import UIKit

class ShoppingListViewController: UIViewController {

    // MARK: - Properties
    private var shoppingItems: [ShoppingItem] = []
    private var availableItems: [String] = [
        "Молоко", "Хлеб", "Яйца", "Сахар", "Соль",
        "Масло", "Сыр", "Кофе", "Чай", "Мука"
    ]

    // MARK: - UI Components
    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.register(ShoppingItemCell.self, forCellReuseIdentifier: "ShoppingItemCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.tableFooterView = UIView()
        tableView.rowHeight = 70
        return tableView
    }()

    private let addButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("+ Добавить товар", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.placeholder = "Поиск товаров..."
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        return searchBar
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        setupActions()
        loadData()
        loadAvailableItems()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadAvailableItems()
        tableView.reloadData()
    }

    // MARK: - Setup Methods
    private func setupUI() {
        title = "Список покупок"
        view.backgroundColor = .systemBackground

        view.addSubview(searchBar)
        view.addSubview(tableView)
        view.addSubview(addButton)

        tableView.delegate = self
        tableView.dataSource = self
        searchBar.delegate = self

        // Добавляем кнопку категорий и кнопку поделиться
        let categoriesButton = UIBarButtonItem(
            image: UIImage(systemName: "list.bullet"),
            style: .plain,
            target: self,
            action: #selector(showCategories)
        )
        
        let shareButton = UIBarButtonItem(
            image: UIImage(systemName: "square.and.arrow.up"),
            style: .plain,
            target: self,
            action: #selector(shareList)
        )
        
        navigationItem.rightBarButtonItems = [shareButton, categoriesButton]
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            tableView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: addButton.topAnchor, constant: -16),

            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            addButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            addButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    private func setupActions() {
        addButton.addTarget(self, action: #selector(addItemTapped), for: .touchUpInside)
    }

    // MARK: - Data Methods
    private func saveData() {
        do {
            let data = try JSONEncoder().encode(shoppingItems)
            UserDefaults.standard.set(data, forKey: "shoppingItems")
        } catch {
            print("Ошибка сохранения: \(error)")
        }
    }

    private func loadData() {
        guard let data = UserDefaults.standard.data(forKey: "shoppingItems") else { 
            // Если данных нет, создаем начальные товары в категории "Без категории"
            createInitialItems()
            return 
        }
        
        do {
            let loadedItems = try JSONDecoder().decode([ShoppingItem].self, from: data)
            shoppingItems = loadedItems
            
            // Проверяем и исправляем категории у старых товаров
            fixCategoriesForOldItems()
            
            tableView.reloadData()
        } catch {
            print("Ошибка загрузки: \(error)")
            createInitialItems()
        }
    }
    
    private func createInitialItems() {
        // Все начальные товары добавляем в категорию "Без категории"
        for itemName in availableItems {
            let newItem = ShoppingItem(name: itemName, category: "Без категории", quantity: 1)
            shoppingItems.append(newItem)
        }
        saveData()
        tableView.reloadData()
    }
    
    private func fixCategoriesForOldItems() {
        var needsSave = false
        
        for i in 0..<shoppingItems.count {
            // Если категория пустая или не существует, устанавливаем "Без категории"
            if shoppingItems[i].category.isEmpty || 
               !CategoryInfo.allCategories.contains(where: { $0.name == shoppingItems[i].category }) {
                shoppingItems[i].category = "Без категории"
                needsSave = true
            }
        }
        
        if needsSave {
            saveData()
        }
    }

    private func filteredItems() -> [ShoppingItem] {
        let searchText = searchBar.text ?? ""
        
        if searchText.isEmpty {
            return shoppingItems
        } else {
            return shoppingItems.filter { $0.name.lowercased().contains(searchText.lowercased()) }
        }
    }

    // MARK: - Actions
    @objc private func addItemTapped() {
        let alert = UIAlertController(title: "Добавить товар", message: nil, preferredStyle: .actionSheet)

        // Добавление существующих товаров (показываем товары, а не категории)
        for item in availableItems {
            alert.addAction(UIAlertAction(title: item, style: .default, handler: { _ in
                self.addItemWithDefaultCategory(itemName: item)
            }))
        }

        // Добавление нового товара
        alert.addAction(UIAlertAction(title: "Новый товар...", style: .default, handler: { _ in
            self.showAddNewItemAlert()
        }))

        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
    
    private func addItemWithDefaultCategory(itemName: String) {
        // Все новые товары добавляем в категорию "Без категории"
        let newItem = ShoppingItem(name: itemName, category: "Без категории", quantity: 1)
        shoppingItems.append(newItem)
        saveData()
        tableView.reloadData()
    }

    @objc private func showCategories() {
        let categoriesVC = CategoriesViewController()
        navigationController?.pushViewController(categoriesVC, animated: true)
    }
    
    @objc private func shareList() {
        var shareText = "Мой список покупок:\n\n"
        
        // Группируем по категориям
        let groupedItems = Dictionary(grouping: shoppingItems) { $0.category }
        
        for (category, items) in groupedItems.sorted(by: { $0.key < $1.key }) {
            let activeItems = items.filter { !$0.isCompleted }
            let completedItems = items.filter { $0.isCompleted }
            
            if !activeItems.isEmpty || !completedItems.isEmpty {
                shareText += "\(category):\n"
                
                if !activeItems.isEmpty {
                    for item in activeItems {
                        shareText += "• \(item.name) - \(item.quantity) шт.\n"
                    }
                }
                
                if !completedItems.isEmpty {
                    for item in completedItems {
                        shareText += "• ✓ \(item.name) - \(item.quantity) шт.\n"
                    }
                }
                
                shareText += "\n"
            }
        }
        
        let activityVC = UIActivityViewController(activityItems: [shareText], applicationActivities: nil)
        present(activityVC, animated: true)
    }

    // MARK: - Helper Methods
    private func showAddNewItemAlert() {
        let alert = UIAlertController(title: "Новый товар", message: "Введите название товара", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "Название товара"
            textField.autocapitalizationType = .sentences
        }
        
        let addAction = UIAlertAction(title: "Добавить", style: .default, handler: { _ in
            guard let text = alert.textFields?.first?.text, !text.isEmpty else { return }
            
            // Добавляем в список доступных товаров
            if !self.availableItems.contains(text) {
                self.availableItems.append(text)
                self.saveAvailableItems()
            }
            
            // Добавляем товар в категорию "Без категории"
            let newItem = ShoppingItem(name: text, category: "Без категории", quantity: 1)
            self.shoppingItems.append(newItem)
            self.saveData()
            self.tableView.reloadData()
        })
        
        alert.addAction(addAction)
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }

    private func saveAvailableItems() {
        UserDefaults.standard.set(availableItems, forKey: "availableItems")
    }

    private func loadAvailableItems() {
        if let items = UserDefaults.standard.stringArray(forKey: "availableItems") {
            availableItems = items
        }
    }

    private func showEditAlert(for item: ShoppingItem) {
        let alert = UIAlertController(title: "Изменить товар", message: nil, preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.text = item.name
            textField.placeholder = "Название товара"
        }
        
        alert.addAction(UIAlertAction(title: "Сохранить", style: .default, handler: { _ in
            guard let name = alert.textFields?[0].text, !name.isEmpty else { return }
            
            if let index = self.shoppingItems.firstIndex(where: { $0.id == item.id }) {
                self.shoppingItems[index].name = name
                self.saveData()
                self.tableView.reloadData()
            }
        }))
        
        alert.addAction(UIAlertAction(title: "Удалить", style: .destructive, handler: { _ in
            self.shoppingItems.removeAll { $0.id == item.id }
            self.saveData()
            self.tableView.reloadData()
        }))
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - UITableView DataSource & Delegate
extension ShoppingListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredItems().count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ShoppingItemCell", for: indexPath) as! ShoppingItemCell
        let item = filteredItems()[indexPath.row]
        cell.configure(with: item)
        cell.delegate = self
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = filteredItems()[indexPath.row]
        
        // Переключаем статус выполнения при нажатии на ячейку
        if let index = shoppingItems.firstIndex(where: { $0.id == item.id }) {
            shoppingItems[index].isCompleted.toggle()
            saveData()
            tableView.reloadRows(at: [indexPath], with: .automatic)
        }
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Удалить") { _, _, completionHandler in
            let item = self.filteredItems()[indexPath.row]
            self.shoppingItems.removeAll { $0.id == item.id }
            self.saveData()
            self.tableView.reloadData()
            completionHandler(true)
        }

        deleteAction.backgroundColor = .systemRed

        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
    
    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        let item = filteredItems()[indexPath.row]
        
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { suggestedActions in
            let editAction = UIAction(
                title: "Изменить",
                image: UIImage(systemName: "pencil")
            ) { action in
                self.showEditAlert(for: item)
            }
            
            let changeCategoryAction = UIAction(
                title: "Изменить категорию",
                image: UIImage(systemName: "folder")
            ) { action in
                self.showCategoryChangeAlert(for: item)
            }
            
            return UIMenu(title: "", children: [editAction, changeCategoryAction])
        }
    }
    
    private func showCategoryChangeAlert(for item: ShoppingItem) {
        let alert = UIAlertController(
            title: "Выберите категорию",
            message: "Товар: \(item.name)\nТекущая категория: \(item.category)",
            preferredStyle: .actionSheet
        )
        
        for categoryInfo in CategoryInfo.allCategories {
            alert.addAction(UIAlertAction(title: categoryInfo.name, style: .default, handler: { _ in
                if let index = self.shoppingItems.firstIndex(where: { $0.id == item.id }) {
                    self.shoppingItems[index].category = categoryInfo.name
                    self.saveData()
                    self.tableView.reloadData()
                }
            }))
        }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - ShoppingItemCellDelegate
extension ShoppingListViewController: ShoppingItemCellDelegate {
    func didChangeQuantity(for item: ShoppingItem, newQuantity: Int) {
        if let index = shoppingItems.firstIndex(where: { $0.id == item.id }) {
            shoppingItems[index].quantity = newQuantity
            saveData()
        }
    }
}

// MARK: - UISearchBarDelegate
extension ShoppingListViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        tableView.reloadData()
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        searchBar.resignFirstResponder()
        tableView.reloadData()
    }
}
