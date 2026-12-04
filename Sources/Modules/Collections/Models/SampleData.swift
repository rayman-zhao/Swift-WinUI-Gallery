import ControlsModule
import Foundation
import RsUI
import WinUI

/// 上游 ListView 页的 Contact：名字和公司来自 Assets/SampleMedia/Contacts.txt，每三行一条。
final class Contact {
    init(_ firstName: String, _ lastName: String, _ company: String) {
        self.firstName = firstName
        self.lastName = lastName
        self.company = company
    }

    let firstName: String
    let lastName: String
    let company: String
    var name: String { firstName + " " + lastName }

    static func getContacts() -> [Contact] {
        guard let path = App.context.resourceBundle.path(forResource: "Contacts", ofType: "txt"),
            let text = try? String(contentsOf: URL(fileURLWithPath: path), encoding: .utf8)
        else { return [] }
        let lines = text.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        return stride(from: 0, to: lines.count - 2, by: 3).map { Contact(lines[$0], lines[$0 + 1], lines[$0 + 2]) }
    }

    /// 上游的 GetContactsGroupedAsync：按姓氏首字母分组，按字母排序。
    static func getContactsGrouped() -> [GroupInfoList] {
        Dictionary(grouping: getContacts(), by: { $0.lastName.prefix(1).uppercased() })
            .sorted { $0.key < $1.key }
            .map { GroupInfoList($0.key, $0.value) }
    }
}

/// 上游的 GroupInfoList（List<object> + Key）。CollectionViewSource 没有 ItemsPath 时把每个组当作可枚举对象
/// 取组内条目，所以组实现 IBindableIterable。
@MainActor
final class GroupInfoList: IBindableIterable {
    init(_ key: String, _ contacts: [Contact]) {
        self.key = key
        self.contacts = contacts
    }

    let key: String
    let contacts: [Contact]

    func first() throws -> WinUI.AnyIBindableIterator! {
        ContactIterator(contacts)
    }
}

@MainActor
private final class ContactIterator: IBindableIterator {
    init(_ contacts: [Contact]) {
        self.contacts = contacts
    }

    private let contacts: [Contact]
    private var index = 0

    var hasCurrent: Bool { index < contacts.count }
    var current: Any! { hasCurrent ? contacts[index] : nil }

    func moveNext() throws -> Bool {
        index += 1
        return index < contacts.count
    }
}

/// 上游 ConnectedAnimationPage.xaml.cs 里的 CustomDataObject：Item 1…N 配 LandscapeImage{n}.jpg。
final class CustomDataObject {
    init(_ number: Int) {
        title = "Item \(number)"
        imageLocation = "LandscapeImage\(number)"
        views = String(Int.random(in: 100..<1000))
        likes = String(Int.random(in: 10..<100))
        description = Self.dummyTexts[(number - 1) % Self.dummyTexts.count]
    }

    let title: String
    /// 图片在应用的资源包里（上游是 ms-appx 路径），显示时经 `sampleImage` 加载。
    let imageLocation: String
    let views: String
    let likes: String
    let description: String

    /// 上游默认 8 项，ItemsView 页要全部 13 项。
    static func getDataObjects(includeAllItems: Bool = false) -> [CustomDataObject] {
        (1...(includeAllItems ? 13 : 8)).map(CustomDataObject.init)
    }

    private static let dummyTexts = [
        "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer id facilisis lectus. Cras nec convallis ante, quis pulvinar tellus. Integer dictum accumsan pulvinar. Pellentesque eget enim sodales sapien vestibulum consequat.",
        "Nullam eget mattis metus. Donec pharetra, tellus in mattis tincidunt, magna ipsum gravida nibh, vitae lobortis ante odio vel quam.",
        "Quisque accumsan pretium ligula in faucibus. Mauris sollicitudin augue vitae lorem cursus condimentum quis ac mauris. Pellentesque quis turpis non nunc pretium sagittis. Nulla facilisi. Maecenas eu lectus ante. Proin eleifend vel lectus non tincidunt. Fusce condimentum luctus nisi, in elementum ante tincidunt nec.",
        "Aenean in nisl at elit venenatis blandit ut vitae lectus. Praesent in sollicitudin nunc. Pellentesque justo augue, pretium at sem lacinia, scelerisque semper erat. Ut cursus tortor at metus lacinia dapibus.",
        "Ut consequat magna luctus justo egestas vehicula. Integer pharetra risus libero, et posuere justo mattis et.",
        "Proin malesuada, libero vitae aliquam venenatis, diam est faucibus felis, vitae efficitur erat nunc non mauris. Suspendisse at sodales erat.",
        "Aenean vulputate, turpis non tincidunt ornare, metus est sagittis erat, id lobortis orci odio eget quam. Suspendisse ex purus, lobortis quis suscipit a, volutpat vitae turpis.",
        "Duis facilisis, quam ut laoreet commodo, elit ex aliquet massa, non varius tellus lectus et nunc. Donec vitae risus ut ante pretium semper. Phasellus consectetur volutpat orci, eu dapibus turpis. Fusce varius sapien eu mattis pharetra.",
    ]
}

/// 上游 ListView 页“消息/日志”示例的 Message：靠左是收到的，靠右是发出的。
final class Message {
    init(_ number: Int, sent: Bool) {
        text = "Message \(number)"
        date = Date()
        alignment = sent ? .right : .left
    }

    let text: String
    let date: Date
    /// 靠左是收到的，靠右是发出的。
    let alignment: HorizontalAlignment
}

/// 上游 TreeView 页的 ExplorerItem。
final class ExplorerItem {
    enum ExplorerItemType {
        case folder
        case file
    }

    init(_ name: String, _ type: ExplorerItemType, _ children: [ExplorerItem] = []) {
        self.name = name
        self.type = type
        self.children = children
    }

    let name: String
    let type: ExplorerItemType
    let children: [ExplorerItem]

    static func getData() -> [ExplorerItem] {
        [
            ExplorerItem(
                "Documents", .folder,
                [
                    ExplorerItem("ProjectProposal", .file),
                    ExplorerItem("BudgetReport", .file),
                ]),
            ExplorerItem("Projects", .folder, [ExplorerItem("Project Plan", .file)]),
        ]
    }
}

/// 上游 ItemsRepeater 页“基本”示例的 Bar：同一个长度换算成横条、竖条、圆三种画法的尺寸。
final class Bar {
    init(_ length: Double, _ max: Double) {
        self.length = length
        maxLength = max
        height = length / 4
        maxHeight = max / 4
        diameter = length / 6
        maxDiameter = max / 6
    }

    let length: Double
    let maxLength: Double
    let height: Double
    let maxHeight: Double
    let diameter: Double
    let maxDiameter: Double
}

/// 上游 ItemsRepeater 页“嵌套”示例的 NestedCategory。
final class NestedCategory {
    init(_ name: String, _ items: [String]) {
        categoryName = name
        categoryItems = items
    }

    let categoryName: String
    let categoryItems: [String]
}

/// 上游 ItemsRepeater 页“内容较重的虚拟化布局”示例的 Recipe。
final class Recipe {
    init(_ number: Int) {
        num = number
        name = "Recipe \(number)"
        color = Self.colors[number % Self.colors.count]
    }

    let num: Int
    let name: String
    let color: String
    var ingredients = ""
    var ingredientList: [String] = []

    /// 每份食谱各取水果、蔬菜、谷物、蛋白一样，再加 0–3 样 extras，条目高度因此不同。
    func randomizeIngredients() {
        var picked = [Self.fruits, Self.vegetables, Self.grains, Self.proteins].map { $0.randomElement()! }
        ingredients = picked.joined(separator: "\n")
        for _ in 0..<Int.random(in: 0..<4) {
            let extra = Self.extras.randomElement()!
            guard !picked.contains(extra) else { continue }
            ingredients += "\n" + extra
            picked.append(extra)
        }
        ingredientList = picked
    }

    static func getRecipeList() -> [Recipe] {
        let recipes = (0..<1000).map(Recipe.init)
        for recipe in recipes { recipe.randomizeIngredients() }
        return recipes
    }

    static let colors = [
        "Blue", "BlueViolet", "Crimson", "DarkCyan", "DarkGoldenrod", "DarkMagenta", "DarkOliveGreen", "DarkRed",
        "DarkSlateBlue", "DeepPink", "IndianRed", "MediumSlateBlue", "Maroon", "MidnightBlue", "Peru",
        "SaddleBrown", "SteelBlue", "OrangeRed", "Firebrick", "DarkKhaki",
    ]
    static let fruits = ["Apricots", "Bananas", "Grapes", "Strawberries", "Watermelon", "Plums", "Blueberries"]
    static let vegetables = ["Broccoli", "Spinach", "Sweet potato", "Cauliflower", "Onion", "Brussels sprouts", "Carrots"]
    static let grains = ["Rice", "Quinoa", "Pasta", "Bread", "Farro", "Oats", "Barley"]
    static let proteins = ["Steak", "Chicken", "Tofu", "Salmon", "Pork", "Chickpeas", "Eggs"]
    private static let extras = [
        "Garlic", "Lemon", "Butter", "Lime", "Feta Cheese", "Parmesan Cheese", "Breadcrumbs",
    ]
}
