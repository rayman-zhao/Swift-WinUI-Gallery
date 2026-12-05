import ControlsModule
import CppWinRT
import Foundation
import RsUI
import WinUI
import WindowsFoundation

// 挂在控件自身上的事件处理器从 sender 取这个控件、不捕获它：捕获会造成引用环，页面重建后旧页整棵树留在内存里。

/// 列表示例的可观察条目集合。`single_threaded_observable_vector` 只收字符串，模型对象逐个 Append 进空向量；
/// 取回（ItemClick、ContainerContentChanging 的 Item 等）仍是同一个 Swift 对象。
func items<T>(_ objects: [T]) -> WinUI.IVectorAny? {
    let vector = single_threaded_observable_vector([])
    for object in objects { try? vector?.Append(object) }
    return vector
}

/// 示例图片在应用的资源包里，上游的 ms-appx 路径寻址不到，按文件名加载。
func sampleImage(_ name: String, type: String = "jpg") -> BitmapImage {
    let source = BitmapImage()
    source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: name, ofType: type)!).absoluteString)
    return source
}

/// NumberBox 的值转成整数，对应上游的 (int) 强转：输入框清空时 NumberBox 报告 NaN，C# 的强转不抛异常，
/// Swift 的 Int32(_:) 会陷阱，这里按 0 处理。
func int32(_ value: Double) -> Int32 {
    value.isFinite && abs(value) < Double(Int32.max) ? Int32(value) : 0
}

// 列表示例的 DataTemplate 不带绑定：XamlReader 没有 x:Bind，带属性路径的 {Binding} 在当前投影下也不能用
// （模型实现 ICustomPropertyProvider 后 XAML 取值即崩溃）。模板里的元素起名字，容器就绪后在代码里按条目填值。
extension FrameworkElement {
    /// 模板里具名的 TextBlock / Image。
    func textBlock(_ name: String) -> TextBlock {
        try! findName(name) as! TextBlock
    }

    func image(_ name: String) -> Image {
        try! findName(name) as! Image
    }
}

/// CustomDataObject 条目的模板填充：模板里有哪个具名元素就填哪个（Image / Title / Description / Views / Likes）。
func fill(_ item: CustomDataObject, in root: FrameworkElement) {
    if let image = try? root.findName("Image") as? Image {
        image.source = sampleImage(item.imageLocation)
        try? AutomationProperties.setName(image, item.title)
    }
    setText("Title", item.title, in: root)
    setText("Description", item.description, in: root)
    setText("Views", item.views, in: root)
    setText("Likes", item.likes, in: root)
}

/// Contact 条目的模板填充（Name / Company，有哪个填哪个）。
func fill(_ contact: Contact, in root: FrameworkElement) {
    setText("Name", contact.name, in: root)
    setText("Company", contact.company, in: root)
}

private func setText(_ name: String, _ value: String, in root: FrameworkElement) {
    (try? root.findName(name) as? TextBlock)?.text = value
}

/// 从 Any? 里取出 WinRT 装箱的字符串（集合与事件参数里的字符串元素）。
func boxedString(_ value: Any?) -> String? {
    (value as? String) ?? (value as? WindowsFoundation.IInspectable)?.boxedString
}

/// 从 Any? 里取出 WinRT 装箱的 Int32（集合与事件参数里的整数元素）。
func boxedInt32(_ value: Any?) -> Int32? {
    (value as? Int32) ?? (value as? WindowsFoundation.IInspectable)?.boxedInt32
}

/// 结果在创建时就已确定的操作，回调要返回 `IAsyncOperation<Any>` 时用（上游写法是 `Task.FromResult`）。
/// 接口直接由 Swift 类实现：泛型接口按实例生成了实现侧的包装，经类型化的返回值传出即可。
nonisolated final class CompletedOperation: WindowsFoundation.IAsyncOperation<Any?>, @unchecked Sendable {
    init(_ result: Any?) {
        self.result = result
    }

    private let result: Any?
    private let lock = NSLock()
    private var handler: WindowsFoundation.AsyncOperationCompletedHandler<Any?>?

    func getResults() throws -> Any? { result }

    var completed: WindowsFoundation.AsyncOperationCompletedHandler<Any?>? {
        get {
            lock.lock()
            defer { lock.unlock() }
            return handler
        }
        set {
            lock.lock()
            handler = newValue
            lock.unlock()
            // 不在 put_Completed 里同步回调（调用方会被重入）；XAML 的处理器还必须回主线程，否则 RPC_E_WRONG_THREAD
            guard let newValue else { return }
            Task { @MainActor in try? newValue(self, .completed) }
        }
    }

    func cancel() throws {}
    func close() throws {}
    var errorCode: Int32 { 0 }
    var id: UInt32 { 1 }
    var status: WindowsFoundation.AsyncStatus { .completed }
}

/// 颜色名 → 画刷。上游靠 x:Bind 把颜色名转成 Brush，这里借 XAML 解析器的颜色名转换。
func brush(named color: String) -> SolidColorBrush {
    try! XamlReader.load(#"<SolidColorBrush xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Color="\#(color)"/>"#) as! SolidColorBrush
}

extension WinUI.IVectorAny {
    /// 向量里的模型对象按原 Swift 实例取回。
    func objects<T>(as type: T.Type) -> [T] {
        (0..<((try? get_Size()) ?? 0)).compactMap { try? GetAt($0) as? T }
    }
}

extension FrameworkElement {
    /// 容器每次复用都会重新走 prepareContainers / prepareElements；以 Tag 作记号，只挂一次事件处理器。
    func whenFirstPrepared(_ wire: () -> Void) {
        guard tag == nil else { return }
        tag = true
        wire()
    }
}

/// 视觉树里第一个指定类型的后代（深度优先）。控件模板里的部件不在控件自己的名称范围里，findName 找不到。
func descendant<T: DependencyObject>(_ type: T.Type, in root: DependencyObject) -> T? {
    if let match = root as? T { return match }
    for index in 0..<((try? VisualTreeHelper.getChildrenCount(root)) ?? 0) {
        if let child = try? VisualTreeHelper.getChild(root, index), let match = descendant(type, in: child) {
            return match
        }
    }
    return nil
}

extension ListViewBase {
    /// 容器就绪（含回收复用）时用条目填模板，fill 收到（条目，模板根元素）。
    func prepareContainers(_ fill: @escaping (Any?, FrameworkElement) -> Void) {
        containerContentChanging.addHandler { _, args in
            guard let args, !args.inRecycleQueue, let root = args.itemContainer?.contentTemplateRoot as? FrameworkElement
            else { return }
            args.handled = true
            fill(args.item, root)
        }
    }

    /// Contact 向量作数据源，容器就绪时填模板。
    func showContacts(_ source: WinUI.IVectorAny?) {
        itemsSource = source
        prepareContainers { item, root in
            guard let contact = item as? Contact else { return }
            fill(contact, in: root)
        }
    }
}

extension ItemsRepeater {
    /// 元素就绪时用条目填模板，fill 收到（条目，模板根元素）。条目从事件的 sender 取，处理器不捕获 repeater 自身。
    func prepareElements(_ fill: @escaping (Any?, FrameworkElement) -> Void) {
        elementPrepared.addHandler { sender, args in
            guard let sender, let args, let element = args.element as? FrameworkElement else { return }
            fill(try? sender.itemsSourceView?.getAt(args.index), element)
        }
    }
}
