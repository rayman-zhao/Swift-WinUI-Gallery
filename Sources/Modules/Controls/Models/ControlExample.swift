import Foundation
import RsUI
import WinUI

/// 一个示例，对应上游的 ControlExample：标题、演示区、可选的输出与选项栏，以及 Source code 展开显示的源码。
/// 源码是手写的教学片段，同上游的 .txt 文件；XAML 示例的 XAML 例外，它与演示区是同一份文本。
/// TODO: 上游的 Substitutions 让显示的源码随选项变化（CalendarView 的 SelectionMode 等）；这里的源码是静态的。
public struct ControlExample {
    let header: String
    /// 示例前面的说明文字（上游页面里夹在示例之间的段落和标题）：没有卡片和源码，示例主题也不作用于它。
    let prose: UIElement?
    let example: UIElement
    let output: UIElement?
    let options: UIElement?
    /// 有源码的语言才有标签页。约定 Swift 片段里 root 是 XAML 的根元素，需要时首行写明它由 XamlReader.load 加载。
    let xaml: String?
    let swift: String?
    /// 演示区是否横向撑满卡片。同上游 ControlExample 的 HorizontalContentAlignment：默认 Left，WebView2、MapControl 页设了 Stretch。
    let stretches: Bool
    /// 示例是否独占页面、撑满页头以下的剩余高度。同上游把 ControlExample 直接当作页面根元素的 WebView2 页；
    /// 其它页面的根是 StackPanel，示例上下叠放、各按内容高度。
    let fillsPage: Bool
    /// 示例里的滚动区域是否就是页面全部的滚动：页面自己不滚，示例拿到视口里页头以下的高度。
    /// 同上游页面的 SuppressHostScrolling（Color、Iconography）；要配 fillsPage，否则页头以下放不下的内容滚不到。
    let selfScrolling: Bool

    /// XAML 示例：xaml 既显示又经 XamlReader 加载成演示区，显示的和运行的是同一份文本。
    /// 根元素缺默认命名空间时补上（XamlReader 要求），显示的也是补全后的文本；wire 在加载后接上事件，
    /// 它抛出的错误是示例写错了，致命退出（同 requireXaml）。prose 是同样方式加载的 XAML 文本，不进源码区；
    /// 说明文字里有要接事件的元素（页内链接）时用 wireProse。
    public init(
        header: String, prose: String? = nil, xaml: String, swift: String? = nil, output: UIElement? = nil, options: UIElement? = nil,
        stretches: Bool = false, fillsPage: Bool = false, selfScrolling: Bool = false,
        wire: (@MainActor (FrameworkElement) throws -> Void)? = nil,
        wireProse: (@MainActor (FrameworkElement) throws -> Void)? = nil
    ) {
        let xaml = Self.withDefaultNamespace(xaml)
        let root: FrameworkElement = App.context.requireXaml(withString: xaml)
        let proseElement: UIElement? = prose.map { App.context.requireXaml(withString: Self.withDefaultNamespace($0)) }
        do {
            try wire?(root)
            if let proseElement, let wireProse { try wireProse(proseElement as! FrameworkElement) }
        } catch {
            fatalError("ControlExample: wiring failed with error: \(error)")
        }
        self.header = header
        self.prose = proseElement
        self.example = root
        self.output = output
        self.options = options
        self.stretches = stretches
        self.fillsPage = fillsPage
        self.selfScrolling = selfScrolling
        self.xaml = xaml
        self.swift = swift
    }

    /// 纯代码示例：make 构建演示区，swift 是它的简化片段；prose 同 XAML 示例。
    public init(
        header: String, prose: String? = nil, swift: String, output: UIElement? = nil, options: UIElement? = nil, stretches: Bool = false,
        make: @MainActor () -> UIElement
    ) {
        self.header = header
        self.prose = prose.map { App.context.requireXaml(withString: Self.withDefaultNamespace($0)) }
        self.example = make()
        self.output = output
        self.options = options
        self.stretches = stretches
        self.fillsPage = false
        self.selfScrolling = false
        self.xaml = nil
        self.swift = swift
    }

    private static func withDefaultNamespace(_ xaml: String) -> String {
        guard !xaml.contains(#"xmlns=""#), let open = xaml.firstIndex(of: "<") else { return xaml }
        let nameEnd = xaml[open...].dropFirst().prefix(while: \.isLetter).endIndex
        return xaml[..<nameEnd] + #" xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation""# + xaml[nameEnd...]
    }
}
