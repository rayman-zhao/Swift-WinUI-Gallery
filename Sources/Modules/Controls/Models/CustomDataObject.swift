import Foundation

/// 上游的 CustomDataObject（定义在 ControlPages 的 ConnectedAnimationPage.xaml.cs 里，ItemsView、连接动画等页共用）：
/// Item 1…N 配 LandscapeImage{n}.jpg。上游的属性可写，这里只在构造时赋值。
public final class CustomDataObject {
    public init(_ number: Int) {
        title = "Item \(number)"
        imageLocation = "LandscapeImage\(number)"
        views = String(Int.random(in: 100..<1000))
        likes = String(Int.random(in: 10..<100))
        description = Self.dummyTexts[(number - 1) % Self.dummyTexts.count]
    }

    public let title: String
    /// 图片在应用的资源包里（上游是 ms-appx 路径），显示时经 `sampleImage` 加载。
    public let imageLocation: String
    public let views: String
    public let likes: String
    public let description: String

    /// 上游默认 8 项，ItemsView 页和连接动画页的卡片网格要全部 13 项。
    public static func getDataObjects(includeAllItems: Bool = false) -> [CustomDataObject] {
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
