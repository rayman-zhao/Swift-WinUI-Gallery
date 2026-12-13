import CppWinRT
import Foundation
import RsUI
import UWP
import WinSDK
import WinUI
import WindowsFoundation

// 各内容模块共用的示例辅助：上游里它们是 ControlPages 命名空间下的公共代码（CustomDataObject、列表填充等）。
// 挂在控件自身上的事件处理器从 sender 取这个控件、不捕获它：捕获会造成引用环，页面重建后旧页整棵树留在内存里。

/// 进程是否有包标识（以 MSIX 安装后运行才有），同上游的 NativeMethods.IsAppPackaged：
/// 徽章通知和 JumpList 只在打包模式下可用，未打包时调用会失败。
public var isPackaged: Bool {
    var length: UInt32 = 0
    return GetCurrentPackageFullName(&length, nil) != APPMODEL_ERROR_NO_PACKAGE
}

/// 列表示例的只读条目源，直接交给 ItemsSource。ItemsSource 认 IBindableIterable，Swift 类可以自己实现这个接口；
/// XAML 建立时枚举一次并缓存条目，取回（ItemClick、ContainerContentChanging 的 Item 等）仍是传入的 Swift 对象。
/// 控件改不了它：原地增删、拖动重排、按身份交回条目的集合用 observableItems。
public func items<T>(_ objects: [T]) -> ItemList {
    ItemList(objects.map { $0 as Any })
}

/// 列表示例的可观察条目集合：原生向量，InsertAt / RemoveAt / Append 会通知控件，拖动重排（CanReorderItems）也改得动。
/// XAML 按对象身份比对条目，要把条目交回 XAML（scrollIntoView、selectedItem、连接动画）的示例也用它：
/// 交回 item(at:) 取出的那个对象，同一个值重新装箱不算。
public func observableItems<T>(_ objects: [T]) -> WinUI.IVectorAny {
    let vector = single_threaded_observable_vector([])!
    for object in objects { try? vector.Append(object) }
    return vector
}

/// items(_:) 的返回值。XAML 不要求 ItemsSource 是向量，能枚举就行。
@MainActor
public final class ItemList: IBindableIterable {
    public init(_ objects: [Any]) {
        self.objects = objects
    }

    private let objects: [Any]

    public func first() throws -> AnyIBindableIterator! {
        BindableArrayIterator(objects)
    }
}

/// 示例图片在应用的资源包里，上游的 ms-appx 路径寻址不到，按文件名加载。
public func sampleImage(_ name: String, type: String = "jpg") -> BitmapImage {
    let source = BitmapImage()
    source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: name, ofType: type)!).absoluteString)
    return source
}

/// 示例图片交给通知平台解析的地址，文件同 sampleImage。通知平台只认 ms-appx、ms-appdata 和 http：
/// 打包后资源包在包根（exe 目录）下，按 ms-appx 寻址；未打包时没有 ms-appx，用文件地址。
public func sampleImageURI(_ name: String, type: String = "jpg") -> Uri {
    let file = URL(fileURLWithPath: App.context.resourceBundle.path(forResource: name, ofType: type)!)
    let packageRoot = URL(fileURLWithPath: Bundle.main.bundlePath).path
    guard isPackaged, file.path.hasPrefix(packageRoot) else { return Uri(file.absoluteString) }
    let relative = file.path.dropFirst(packageRoot.count).trimmingCharacters(in: CharacterSet(charactersIn: "/\\"))
    return Uri("ms-appx:///" + relative)
}

/// NumberBox 的值转成整数，对应上游的 (int) 强转：输入框清空时 NumberBox 报告 NaN，C# 的强转不抛异常，
/// Swift 的 Int32(_:) 会陷阱，这里按 0 处理。
public func int32(_ value: Double) -> Int32 {
    value.isFinite && abs(value) < Double(Int32.max) ? Int32(value) : 0
}

/// 同上，对应上游的 (uint) 强转：负数与超出范围的值也按 0 处理。
public func uint32(_ value: Double) -> UInt32 {
    value.isFinite && value >= 0 && value < Double(UInt32.max) ? UInt32(value) : 0
}

// 列表示例的 DataTemplate 不带绑定：XamlReader 没有 x:Bind，带属性路径的 {Binding} 在当前投影下也不能用
// （模型实现 ICustomPropertyProvider 后 XAML 取值即崩溃）。模板里的元素起名字，容器就绪后在代码里按条目填值。
extension FrameworkElement {
    /// 模板里具名的 TextBlock / Image。
    public func textBlock(_ name: String) -> TextBlock {
        try! findName(name) as! TextBlock
    }

    public func image(_ name: String) -> Image {
        try! findName(name) as! Image
    }
}

/// CustomDataObject 条目的模板填充：模板里有哪个具名元素就填哪个（Image / Title / Description / Views / Likes）。
public func fill(_ item: CustomDataObject, in root: FrameworkElement) {
    if let image = try? root.findName("Image") as? Image {
        image.source = sampleImage(item.imageLocation)
        try? AutomationProperties.setName(image, item.title)
    }
    setText("Title", item.title, in: root)
    setText("Description", item.description, in: root)
    setText("Views", item.views, in: root)
    setText("Likes", item.likes, in: root)
}

private func setText(_ name: String, _ value: String, in root: FrameworkElement) {
    (try? root.findName(name) as? TextBlock)?.text = value
}

/// 从 Any? 里取出 WinRT 装箱的字符串（集合与事件参数里的字符串元素）。
public func boxedString(_ value: Any?) -> String? {
    (value as? String) ?? (value as? WindowsFoundation.IInspectable)?.boxedString
}

/// 从 Any? 里取出 WinRT 装箱的 Int32（集合与事件参数里的整数元素）。
public func boxedInt32(_ value: Any?) -> Int32? {
    (value as? Int32) ?? (value as? WindowsFoundation.IInspectable)?.boxedInt32
}

/// 从 Any? 里取出 WinRT 装箱的 Color（资源字典里的颜色资源）。
public func boxedColor(_ value: Any?) -> UWP.Color? {
    (value as? UWP.Color) ?? (value as? WindowsFoundation.IInspectable)?.boxedColor
}

extension FrameworkElement {
    /// 容器每次复用都会重新走 prepareContainers / prepareElements；以 Tag 作记号，只挂一次事件处理器。
    public func whenFirstPrepared(_ wire: () -> Void) {
        guard tag == nil else { return }
        tag = true
        wire()
    }
}

/// 视觉树里第一个指定类型的后代（含根自身，深度优先）。控件模板里的部件不在控件自己的名称范围里，findName 找不到。
public func descendant<T: DependencyObject>(_ type: T.Type, in root: DependencyObject) -> T? {
    descendants(type, in: root).first
}

/// 视觉树里指定类型的全部后代（含根自身，深度优先）。
public func descendants<T: DependencyObject>(_ type: T.Type, in root: DependencyObject) -> [T] {
    var found: [T] = root as? T == nil ? [] : [root as! T]
    for index in 0..<((try? VisualTreeHelper.getChildrenCount(root)) ?? 0) {
        if let child = try? VisualTreeHelper.getChild(root, index) { found += descendants(type, in: child) }
    }
    return found
}

/// 沿视觉树向上找最近的 T 祖先。挂在元素自己（或它的子孙）事件上的处理器不能捕获它的祖先，成引用环；从 sender 向上找。
public func ancestor<T: DependencyObject>(_ type: T.Type, of element: DependencyObject) -> T? {
    var current = try? VisualTreeHelper.getParent(element)
    while let node = current {
        if let match = node as? T { return match }
        current = try? VisualTreeHelper.getParent(node)
    }
    return nil
}

/// ConnectedAnimation.TryStart 的协调元素参数是 IIterable<UIElement>。接口直接由 Swift 类实现：
/// 泛型实例化经类型化的参数传出即可（同 CompletedOperation）。
public final class ElementList: WindowsFoundation.IIterable<WinUI.UIElement?>, @unchecked Sendable {
    public init(_ elements: [WinUI.UIElement?]) {
        self.elements = elements
    }

    private let elements: [WinUI.UIElement?]

    public func first() -> WindowsFoundation.AnyIIterator<WinUI.UIElement?>? {
        ElementIterator(elements)
    }

    // 纯泛型接口没有现成的 QueryInterface 见证（非泛型接口由投影提供），同数组转向量的适配器一样交给默认实现。
    public func queryInterface(_ iid: WindowsFoundation.IID) -> IUnknownRef? { nil }
}

private final class ElementIterator: WindowsFoundation.IIterator<WinUI.UIElement?>, @unchecked Sendable {
    init(_ elements: [WinUI.UIElement?]) {
        self.elements = elements
    }

    private let elements: [WinUI.UIElement?]
    private var index = 0

    var current: WinUI.UIElement? { elements[index] }
    var hasCurrent: Bool { index < elements.count }

    func queryInterface(_ iid: WindowsFoundation.IID) -> IUnknownRef? { nil }

    func moveNext() -> Bool {
        index += 1
        return hasCurrent
    }

    func getMany(_ items: inout [WinUI.UIElement?]) -> UInt32 {
        let rest = Array(elements.dropFirst(index))
        index = elements.count
        items += rest
        return UInt32(rest.count)
    }
}

/// 实现了 IBindableIterable 的条目源（ItemList，以及分组源里的组）用它交出条目：CollectionViewSource 没有 ItemsPath 时
/// 把每个组当作可枚举对象，调用 First 取迭代器。条目经 WinRT 往返后仍是传入的 Swift 对象。
public final class BindableArrayIterator: IBindableIterator, @unchecked Sendable {
    public init(_ items: [Any]) {
        self.items = items
    }

    private let items: [Any]
    private var index = 0

    public var hasCurrent: Bool { index < items.count }
    public var current: Any! { hasCurrent ? items[index] : nil }

    public func moveNext() throws -> Bool {
        index += 1
        return hasCurrent
    }
}

extension ListViewBase {
    /// 容器就绪（含回收复用）时用条目填模板，fill 收到（条目，模板根元素）。
    public func prepareContainers(_ fill: @escaping @MainActor (Any?, FrameworkElement) -> Void) {
        containerContentChanging.addHandler { _, args in
            guard let args, !args.inRecycleQueue, let root = args.itemContainer?.contentTemplateRoot as? FrameworkElement
            else { return }
            args.handled = true
            fill(args.item, root)
        }
    }
}

extension ItemsRepeater {
    /// 元素就绪时用条目填模板，fill 收到（条目，模板根元素）。条目从事件的 sender 取，处理器不捕获 repeater 自身。
    public func prepareElements(_ fill: @escaping @MainActor (Any?, FrameworkElement) -> Void) {
        elementPrepared.addHandler { sender, args in
            guard let sender, let args, let element = args.element as? FrameworkElement else { return }
            fill(try? sender.itemsSourceView?.getAt(args.index), element)
        }
    }
}
