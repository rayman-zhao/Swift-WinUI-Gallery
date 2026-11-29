import ControlsModule
import Foundation
import RsFoundation
import RsUI
import WinAppSDK
import WinUI
import WindowsFoundation

/// 主页顶部的大图横幅与外链磁贴，对应上游的 HomePageHeader（含 Tile）。
/// 由页面持有：磁贴条的滚动对象只被自己的事件闭包弱引用。
final class HomePageHeader {
    let root: Grid

    private let tilesScroller: HorizontalScroller

    init() {
        root = App.context.requireXaml(withString: headerXAML, trTable: "HomeModule")

        let title: TextBlock = root.requireElement("Title")
        title.text = App.context.tr(App.context.productName, table: "App")
        let subtitle: TextBlock = root.requireElement("Subtitle")
        subtitle.text = "Windows App SDK \(RuntimeInfo.sdkVersion)"

        let tiles = StackPanel()
        tiles.orientation = .horizontal
        tiles.spacing = 12
        for tile in headerTiles {
            let view: Grid = App.context.requireXamlView(withString: tileXAML(tile), trTable: "HomeModule")
            tiles.children.append(view)
        }
        tilesScroller = HorizontalScroller(content: tiles)
        let scrollerHost: ContentPresenter = root.requireElement("ScrollerHost")
        scrollerHost.content = tilesScroller.root

        // 合成视觉盖在宿主自己的 XAML 子元素上，宿主须是只装头图的 MaskHost，否则会盖住标题和磁贴。
        let maskHost: Grid = root.requireElement("MaskHost")
        if !applyOpacityMask(to: maskHost, source: root.requireElement("ImageHost"), mask: root.requireElement("Mask")) {
            log.warning("HomePageHeader: opacity mask setup failed; the hero image shows without fade")
        }
    }
}

/// 以 mask 的 alpha 通道遮罩 source，对应上游的 OpacityMaskView：两者各渲染进一张合成视觉面，
/// 由 MaskBrush 合成后挂到 host 的子视觉上，XAML 里的原元素透明度置 0。
/// 横幅底部因此渐隐到 Mica 背景里，用页面底色的渐变覆盖得不到这个效果。
@discardableResult
private func applyOpacityMask(to host: Grid, source: UIElement, mask: UIElement) -> Bool {
    guard
        let compositor = try? CompositionTarget.getCompositorForCurrentThread(),
        let masked = surfaceBrush(of: source, compositor),
        let alpha = surfaceBrush(of: mask, compositor),
        let maskBrush = try? compositor.createMaskBrush(),
        let visual = try? compositor.createSpriteVisual()
    else { return false }
    maskBrush.source = masked.brush
    maskBrush.mask = alpha.brush
    visual.relativeSizeAdjustment = Vector2(x: 1, y: 1)
    visual.brush = maskBrush
    // 合成视觉挂到 host 之后才隐藏原元素：中途失败时图片照常显示，只是不再渐隐。
    guard (try? ElementCompositionPreview.setElementChildVisual(host, visual)) != nil else { return false }
    masked.visual.opacity = 0
    alpha.visual.opacity = 0
    return true
}

/// 视觉面只取元素自身尺寸范围，SourceSize 跟随元素的 Size。
private func surfaceBrush(of element: UIElement, _ compositor: Compositor) -> (brush: CompositionSurfaceBrush, visual: Visual)? {
    guard
        let visual = try? ElementCompositionPreview.getElementVisual(element),
        let surface = try? compositor.createVisualSurface(),
        let size = try? compositor.createExpressionAnimation("visual.Size")
    else { return nil }
    do {
        surface.sourceVisual = visual
        try size.setReferenceParameter("visual", visual)
        try surface.startAnimation("SourceSize", size)
        guard let brush = try compositor.createSurfaceBrush(surface) else { return nil }
        return (brush, visual)
    } catch {
        return nil
    }
}

private struct HeaderTile {
    let title: String
    let description: String
    let url: String
    let icon: TileIcon
}

/// 标题与描述是 HomeModule 字符串表的 key。
private let headerTiles = [
    HeaderTile(
        title: "Getting started",
        description: "Get started with WinUI and explore detailed documentation.",
        url: "https://aka.ms/winui-getstarted",
        icon: .image("Tile-WinUI")),
    HeaderTile(
        title: "Design",
        description: "Guidelines and toolkits for creating stunning WinUI experiences.",
        url: "https://learn.microsoft.com/windows/apps/design/",
        icon: .image("Tile-WindowsDesign")),
    HeaderTile(
        title: "WinUI on GitHub",
        description: "Explore the WinUI source code and repository.",
        url: "https://github.com/microsoft/microsoft-ui-xaml",
        icon: .gitHub),
    HeaderTile(
        title: "RsUI on GitHub",
        description: "The Swift application framework for WinUI that this gallery is built on.",
        url: "https://github.com/rayman-zhao/RsUI",
        icon: .gitHub),
    HeaderTile(
        title: "Swift/WinRT on GitHub",
        description: "The Swift language projection for WinRT, by The Browser Company.",
        url: "https://github.com/thebrowsercompany/swift-winrt",
        icon: .gitHub),
    HeaderTile(
        title: "Code samples",
        description: "Find samples that demonstrate specific tasks, features, and APIs.",
        url: "https://learn.microsoft.com/windows/apps/get-started/samples",
        icon: .glyph("&#xE943;")),
    HeaderTile(
        title: "Partner Center",
        description: "Upload your app to the Store.",
        url: "https://developer.microsoft.com/windows/",
        icon: .storeIcon),
]

private enum TileIcon {
    case image(String)
    /// Partner Center 的图标有深浅两份，随主题切换。
    case storeIcon
    case glyph(String)
    case gitHub

    var xaml: String {
        switch self {
        case .image(let name):
            "<Image Source=\"\(imageSource(name))\"/>"
        case .storeIcon:
            """
            <Grid>
                <Image Source="\(imageSource("StoreIconLight"))" Visibility="{ThemeResource StoreIconLightVisibility}"/>
                <Image Source="\(imageSource("StoreIconDark"))" Visibility="{ThemeResource StoreIconDarkVisibility}"/>
            </Grid>
            """
        case .glyph(let glyph):
            "<FontIcon Margin=\"0,8,0,0\" FontSize=\"24\" Foreground=\"{ThemeResource TextFillColorPrimaryBrush}\" Glyph=\"\(glyph)\"/>"
        case .gitHub:
            "<Viewbox><PathIcon Data=\"\(gitHubIconPath)\" Foreground=\"{ThemeResource TextFillColorPrimaryBrush}\"/></Viewbox>"
        }
    }
}

/// 资源包里的图片不在 exe 目录下，ms-appx 寻址不到，XAML 里直接写 file URI。
func imageSource(_ name: String) -> String {
    App.context.resourceBundle.path(forResource: name, ofType: "png").map { URL(fileURLWithPath: $0).absoluteString } ?? ""
}

private func tileXAML(_ tile: HeaderTile) -> String {
    """
    <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
          xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
          Width="232" Height="172" Background="{ThemeResource AcrylicBackgroundFillColorDefaultBrush}"
          BorderBrush="{ThemeResource SurfaceStrokeColorFlyoutBrush}" CornerRadius="8">
        <Grid.Resources>
            <ResourceDictionary>
                <ResourceDictionary.ThemeDictionaries>
                    <ResourceDictionary x:Key="Default">
                        <SolidColorBrush x:Key="HyperlinkButtonBorderBrush" Color="{ThemeResource ControlStrokeColorDefault}"/>
                        <SolidColorBrush x:Key="HyperlinkButtonBorderBrushPointerOver" Color="{ThemeResource ControlStrokeColorSecondary}"/>
                        <SolidColorBrush x:Key="HyperlinkButtonBorderBrushPressed" Color="{ThemeResource ControlStrokeColorDefault}"/>
                        <SolidColorBrush x:Key="HyperlinkButtonBorderBrushDisabled" Color="{ThemeResource ControlStrokeColorDefault}"/>
                    </ResourceDictionary>
                    <ResourceDictionary x:Key="Light">
                        <Visibility x:Key="StoreIconLightVisibility">Visible</Visibility>
                        <Visibility x:Key="StoreIconDarkVisibility">Collapsed</Visibility>
                    </ResourceDictionary>
                    <ResourceDictionary x:Key="Dark">
                        <Visibility x:Key="StoreIconLightVisibility">Collapsed</Visibility>
                        <Visibility x:Key="StoreIconDarkVisibility">Visible</Visibility>
                    </ResourceDictionary>
                    <ResourceDictionary x:Key="HighContrast">
                        <SolidColorBrush x:Key="HyperlinkButtonBorderBrush" Color="{ThemeResource SystemColorButtonTextColor}"/>
                        <SolidColorBrush x:Key="HyperlinkButtonBorderBrushPointerOver" Color="{ThemeResource SystemColorButtonTextColor}"/>
                        <SolidColorBrush x:Key="HyperlinkButtonBorderBrushPressed" Color="{ThemeResource SystemColorButtonTextColor}"/>
                        <SolidColorBrush x:Key="HyperlinkButtonBorderBrushDisabled" Color="{ThemeResource SystemColorButtonTextColor}"/>
                        <Visibility x:Key="StoreIconLightVisibility">Collapsed</Visibility>
                        <Visibility x:Key="StoreIconDarkVisibility">Visible</Visibility>
                    </ResourceDictionary>
                </ResourceDictionary.ThemeDictionaries>
            </ResourceDictionary>
        </Grid.Resources>
        <HyperlinkButton Padding="-1" HorizontalAlignment="Stretch" VerticalAlignment="Stretch"
                         HorizontalContentAlignment="Stretch" VerticalContentAlignment="Stretch"
                         AutomationProperties.LabeledBy="{Binding ElementName=TitleText}"
                         CornerRadius="{StaticResource OverlayCornerRadius}" NavigateUri="\(tile.url)">
            <Grid Padding="24" VerticalAlignment="Stretch" RowDefinitions="36,*" RowSpacing="16">
                <FontIcon Grid.RowSpan="3" Margin="-12" HorizontalAlignment="Right" VerticalAlignment="Bottom" FontSize="14"
                          Foreground="{ThemeResource TextFillColorSecondaryBrush}" Glyph="&#xE8A7;"/>
                <ContentPresenter HorizontalAlignment="Left" VerticalAlignment="Top">\(tile.icon.xaml)</ContentPresenter>
                <StackPanel Grid.Row="1" Orientation="Vertical" Spacing="4">
                    <TextBlock Name="TitleText" Foreground="{ThemeResource TextFillColorPrimaryBrush}"
                               Style="{StaticResource BodyStrongTextBlockStyle}" Text="{x:Tr \(tile.title)}"/>
                    <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}"
                               Text="{x:Tr \(tile.description)}"/>
                </StackPanel>
            </Grid>
        </HyperlinkButton>
    </Grid>
    """
}

private var headerXAML: String {
    """
    <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
          xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
          RowDefinitions="Auto,Auto,*">
        <Grid.Resources>
            <ResourceDictionary>
                <ResourceDictionary.ThemeDictionaries>
                    <ResourceDictionary x:Key="Light">
                        <LinearGradientBrush x:Key="BackgroundBrush" StartPoint="0.5,0" EndPoint="0.5,1">
                            <GradientStop Offset="0" Color="#CED8E4"/>
                            <GradientStop Offset="1" Color="#D5DBE3"/>
                        </LinearGradientBrush>
                        <SolidColorBrush x:Key="ForegroundBrush" Color="Black"/>
                        <x:Double x:Key="ImageOpacity">0.9</x:Double>
                    </ResourceDictionary>
                    <ResourceDictionary x:Key="Dark">
                        <SolidColorBrush x:Key="BackgroundBrush" Color="#020B20"/>
                        <SolidColorBrush x:Key="ForegroundBrush" Color="White"/>
                        <x:Double x:Key="ImageOpacity">0.8</x:Double>
                    </ResourceDictionary>
                    <ResourceDictionary x:Key="HighContrast">
                        <SolidColorBrush x:Key="BackgroundBrush" Color="Black"/>
                        <SolidColorBrush x:Key="ForegroundBrush" Color="White"/>
                        <x:Double x:Key="ImageOpacity">0.8</x:Double>
                        <LinearGradientBrush x:Key="FadeMaskBrush" StartPoint="0.5,0" EndPoint="0.5,1">
                            <GradientStop Offset="0" Color="White"/>
                            <GradientStop Offset="0.55" Color="White"/>
                            <GradientStop Offset="0.95" Color="Transparent"/>
                            <GradientStop Offset="1" Color="Transparent"/>
                        </LinearGradientBrush>
                    </ResourceDictionary>
                </ResourceDictionary.ThemeDictionaries>
                <LinearGradientBrush x:Key="FadeMaskBrush" StartPoint="0.5,0" EndPoint="0.5,1">
                    <GradientStop Offset="0" Color="White"/>
                    <GradientStop Offset="0.75" Color="White"/>
                    <GradientStop Offset="0.85" Color="Transparent"/>
                    <GradientStop Offset="1" Color="Transparent"/>
                </LinearGradientBrush>
            </ResourceDictionary>
        </Grid.Resources>
        <Grid Name="MaskHost" Grid.RowSpan="3" Height="400">
            <Border Name="ImageHost">
                <Grid Margin="0,-100,0,0" Background="{ThemeResource BackgroundBrush}">
                    <Image Source="\(imageSource("HeroImage"))" Opacity="{ThemeResource ImageOpacity}" Stretch="UniformToFill"/>
                </Grid>
            </Border>
            <Border Name="Mask" Background="{ThemeResource FadeMaskBrush}"/>
        </Grid>
        <StackPanel Margin="36,48,0,0" VerticalAlignment="Center" Orientation="Vertical">
            <TextBlock Name="Subtitle" FontSize="18" Foreground="{ThemeResource ForegroundBrush}"/>
            <TextBlock Name="Title" AutomationProperties.HeadingLevel="Level1" Foreground="{ThemeResource ForegroundBrush}"
                       Style="{StaticResource TitleLargeTextBlockStyle}"/>
        </StackPanel>
        <ContentPresenter Name="ScrollerHost" Grid.Row="2" Margin="0,56,0,0"/>
    </Grid>
    """
}
