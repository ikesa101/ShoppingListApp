import Foundation
import UIKit

struct ShoppingItem: Codable {
    let id: UUID
    var name: String
    var isCompleted: Bool
    var category: String
    var quantity: Int
    
    init(name: String, category: String = "Без категории", quantity: Int = 1) {
        self.id = UUID()
        self.name = name
        self.isCompleted = false  // Всегда false при создании!
        self.category = category
        self.quantity = quantity
    }
}

// Заменяем enum на struct для CategoryInfo
struct CategoryInfo {
    let name: String
    let color: UIColor
    
    // Предопределенные категории как static свойства
    static let безКатегории = CategoryInfo(name: "Без категории", color: .systemGray)
    static let молочные = CategoryInfo(name: "Молочные", color: .systemBlue)
    static let хлебобулочные = CategoryInfo(name: "Хлебобулочные", color: .systemOrange)
    static let напитки = CategoryInfo(name: "Напитки", color: .systemGreen)
    static let мясо = CategoryInfo(name: "Мясо", color: .systemRed)
    static let овощиФрукты = CategoryInfo(name: "Овощи/Фрукты", color: .systemPurple)
    static let бакалея = CategoryInfo(name: "Бакалея", color: .systemBrown)
    static let бытоваяХимия = CategoryInfo(name: "Бытовая химия", color: .systemTeal)
    
    // Массив всех категорий
    static let allCategories: [CategoryInfo] = [
        .безКатегории,
        .молочные,
        .хлебобулочные,
        .напитки,
        .мясо,
        .овощиФрукты,
        .бакалея,
        .бытоваяХимия
    ]
    
    // Получить цвет по имени категории
    static func colorForCategoryName(_ categoryName: String) -> UIColor {
        for category in allCategories {
            if category.name == categoryName {
                return category.color
            }
        }
        return UIColor.systemGray
    }
    
    // Получить CategoryInfo по имени
    static func infoForCategoryName(_ categoryName: String) -> CategoryInfo {
        for category in allCategories {
            if category.name == categoryName {
                return category
            }
        }
        return .безКатегории
    }
}
