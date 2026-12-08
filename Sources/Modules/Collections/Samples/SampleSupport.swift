import Foundation
import RsUI
import WinUI
import WindowsFoundation

// Collections 自己的示例辅助；各模块共用的（CustomDataObject、列表填充、示例图片等）在 ControlsModule 的 SampleSupport.swift。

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

/// Contact 条目的模板填充（Name / Company，有哪个填哪个）。
func fill(_ contact: Contact, in root: FrameworkElement) {
    (try? root.findName("Name") as? TextBlock)?.text = contact.name
    (try? root.findName("Company") as? TextBlock)?.text = contact.company
}

extension ListViewBase {
    /// Contact 集合作数据源：只读的 items(...) 或可增删的 observableItems(...)。容器就绪时填模板。
    func showContacts(_ source: Any?) {
        itemsSource = source
        prepareContainers { item, root in
            guard let contact = item as? Contact else { return }
            fill(contact, in: root)
        }
    }
}
