import UIKit

class CategoriesViewController: UIViewController {
    
    private let tableView = UITableView()
    private var items: [ShoppingItem] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadData()
    }
    
    private func setupUI() {
        title = "Категории"
        view.backgroundColor = .systemBackground
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(CategoryCell.self, forCellReuseIdentifier: "CategoryCell")
        tableView.separatorStyle = .none
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        
        // Кнопка редактирования категорий
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "pencil"),
            style: .plain,
            target: self,
            action: #selector(editCategories)
        )
    }
    
    @objc private func editCategories() {
        let editVC = EditCategoriesViewController()
        let navController = UINavigationController(rootViewController: editVC)
        present(navController, animated: true)
    }
    
    private func loadData() {
        guard let data = UserDefaults.standard.data(forKey: "shoppingItems") else { return }
        do {
            items = try JSONDecoder().decode([ShoppingItem].self, from: data)
            tableView.reloadData()
        } catch {
            print("Ошибка загрузки: \(error)")
        }
    }
}

extension CategoriesViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return CategoryInfo.allCategories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath) as! CategoryCell
        let category = CategoryInfo.allCategories[indexPath.row]
        let itemsInCategory = items.filter { $0.category == category.name }
        
        cell.configure(with: category, itemCount: itemsInCategory.count)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let category = CategoryInfo.allCategories[indexPath.row]
        let itemsInCategory = items.filter { $0.category == category.name }
        
        let detailVC = CategoryDetailViewController(categoryName: category.name, items: itemsInCategory)
        navigationController?.pushViewController(detailVC, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
}

// Кастомная ячейка для категорий
class CategoryCell: UITableViewCell {
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let colorView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 6
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let countLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear
        
        contentView.addSubview(containerView)
        containerView.addSubview(colorView)
        containerView.addSubview(stackView)
        
        stackView.addArrangedSubview(nameLabel)
        stackView.addArrangedSubview(countLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            colorView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            colorView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            colorView.widthAnchor.constraint(equalToConstant: 12),
            colorView.heightAnchor.constraint(equalToConstant: 12),
            
            stackView.leadingAnchor.constraint(equalTo: colorView.trailingAnchor, constant: 12),
            stackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            stackView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        ])
    }
    
    func configure(with category: CategoryInfo, itemCount: Int) {
        nameLabel.text = category.name
        countLabel.text = "\(itemCount) товаров"
        colorView.backgroundColor = category.color
    }
}

// Класс для редактирования категорий
class EditCategoriesViewController: UIViewController {
    
    private let tableView = UITableView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        title = "Редактирование категорий"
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
        
        // Кнопка добавления новой категории
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(addNewCategory)
        )
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Готово",
            style: .done,
            target: self,
            action: #selector(doneTapped)
        )
    }
    
    @objc private func addNewCategory() {
        let alert = UIAlertController(title: "Новая категория", message: "Введите название категории", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "Название категории"
        }
        
        alert.addAction(UIAlertAction(title: "Добавить", style: .default) { _ in
            guard let name = alert.textFields?.first?.text, !name.isEmpty else { return }
            // Здесь можно добавить логику сохранения новой категории
            print("Добавлена новая категория: \(name)")
        })
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        present(alert, animated: true)
    }
    
    @objc private func doneTapped() {
        dismiss(animated: true)
    }
}

extension EditCategoriesViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return CategoryInfo.allCategories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let category = CategoryInfo.allCategories[indexPath.row]
        
        cell.textLabel?.text = category.name
        cell.imageView?.image = UIImage(systemName: "circle.fill")
        cell.imageView?.tintColor = category.color
        cell.accessoryType = .disclosureIndicator
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let category = CategoryInfo.allCategories[indexPath.row]
        
        let alert = UIAlertController(title: "Редактирование категории", message: "Категория: \(category.name)", preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Изменить название", style: .default) { _ in
            self.renameCategory(category)
        })
        
        alert.addAction(UIAlertAction(title: "Изменить цвет", style: .default) { _ in
            self.changeCategoryColor(category)
        })
        
        alert.addAction(UIAlertAction(title: "Удалить категорию", style: .destructive) { _ in
            self.deleteCategory(category)
        })
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func renameCategory(_ category: CategoryInfo) {
        let alert = UIAlertController(title: "Изменить название", message: "Текущее название: \(category.name)", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.text = category.name
            textField.placeholder = "Новое название"
        }
        
        alert.addAction(UIAlertAction(title: "Сохранить", style: .default) { _ in
            guard let newName = alert.textFields?.first?.text, !newName.isEmpty else { return }
            // Здесь можно добавить логику изменения названия категории
            print("Изменено название категории на: \(newName)")
        })
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func changeCategoryColor(_ category: CategoryInfo) {
        let alert = UIAlertController(title: "Выберите цвет", message: "Категория: \(category.name)", preferredStyle: .actionSheet)
        
        let colors: [(name: String, color: UIColor)] = [
            ("Красный", .systemRed),
            ("Оранжевый", .systemOrange),
            ("Желтый", .systemYellow),
            ("Зеленый", .systemGreen),
            ("Синий", .systemBlue),
            ("Фиолетовый", .systemPurple),
            ("Коричневый", .systemBrown),
            ("Серый", .systemGray)
        ]
        
        for colorInfo in colors {
            alert.addAction(UIAlertAction(title: colorInfo.name, style: .default) { _ in
                // Здесь можно добавить логику изменения цвета категории
                print("Изменен цвет категории на: \(colorInfo.name)")
            })
        }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func deleteCategory(_ category: CategoryInfo) {
        let alert = UIAlertController(
            title: "Удалить категорию?",
            message: "Категория \"\(category.name)\" будет удалена. Товары из этой категории будут перемещены в категорию \"Без категории\".",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Удалить", style: .destructive) { _ in
            // Здесь можно добавить логику удаления категории
            print("Удалена категория: \(category.name)")
        })
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        present(alert, animated: true)
    }
}
