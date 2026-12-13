import ControlsModule
import CppWinRT
import Foundation
import RsUI
import WinAppSDK
import WinUI

/// TitleBar 的示例，对应上游 Samples/TitleBar/TitleBarPage.xaml。
/// 上游在 TitleBar 控件的 LayoutUpdated 里调 TitleBarHelper.ApplySystemThemeToCaptionButtons，给主窗口的标题栏按钮补上主题色
///（AppWindow 标题栏按钮的颜色不随运行中的主题更新的变通）。那是上游主窗口的事，这里不带。
enum TitleBarSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [introduction(context), configuration(), dragRegions(), endToEnd()]
    }

    private static func introduction(_ context: WindowContext) -> ControlExample {
        ControlExample(
            header: "",
            xaml: """
                <RichTextBlock>
                    <Paragraph>
                        <Run>For full title bar customization without using the TitleBar control, see the</Run>
                        <Hyperlink Name="AppWindowTitleBarLink">AppWindowTitleBar</Hyperlink>
                        <Run>sample</Run>
                    </Paragraph>
                </RichTextBlock>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! RichTextBlock
                // The link opens the AppWindowTitleBar page, like upstream's Hyperlink.Click handler
                let link = try root.findName("AppWindowTitleBarLink") as! Hyperlink
                link.click.addHandler { _, _ in
                    context.open(URL(string: "rs://controls/item/AppWindowTitleBar")!)
                }
                """,
            wire: { root in
                let link = try root.findName("AppWindowTitleBarLink") as! Hyperlink
                link.click.addHandler { _, _ in
                    context.open(URL(string: "rs://controls/item/AppWindowTitleBar")!)
                }
            })
    }

    private static func configuration() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: configurationOptionsXAML)
        return ControlExample(
            header: tr("TitleBar configuration"),
            xaml: """
                <Grid xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                      BorderBrush="{ThemeResource SurfaceStrokeColorDefaultBrush}" BorderThickness="1" CornerRadius="{StaticResource OverlayCornerRadius}">
                    <TitleBar Name="TitleBarControl" Title="WinUI Gallery" Subtitle="Preview">
                        <TitleBar.Resources>
                            <!-- TitleBar.Content is centered by default. Override to Stretch so the search box can grow with the title bar -->
                            <HorizontalAlignment x:Key="TitleBarContentHorizontalAlignment">Stretch</HorizontalAlignment>
                        </TitleBar.Resources>
                        <TitleBar.IconSource>
                            <ImageIconSource Name="TitleBarIcon"/>
                        </TitleBar.IconSource>
                        <TitleBar.RightHeader>
                            <PersonPicture Width="30" Height="30" Initials="JD"/>
                        </TitleBar.RightHeader>
                        <TitleBar.Content>
                            <AutoSuggestBox MaxWidth="580" HorizontalAlignment="Stretch" VerticalAlignment="Center" PlaceholderText="Search..."
                                            QueryIcon="Find"/>
                        </TitleBar.Content>
                    </TitleBar>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let titleBar: TitleBar = root.requireElement("TitleBarControl")
                let titleBox: TextBox = options.requireElement("TitleBox")
                let subtitleBox: TextBox = options.requireElement("SubtitleBox")
                let backButtonToggle: ToggleSwitch = options.requireElement("BackButtonToggle")
                let paneToggle: ToggleSwitch = options.requireElement("PaneToggle")

                // Upstream binds the title bar's properties to the options
                titleBox.textChanged.addHandler { sender, _ in titleBar.title = (sender as! TextBox).text }
                subtitleBox.textChanged.addHandler { sender, _ in titleBar.subtitle = (sender as! TextBox).text }
                backButtonToggle.toggled.addHandler { sender, _ in titleBar.isBackButtonVisible = (sender as! ToggleSwitch).isOn }
                paneToggle.toggled.addHandler { sender, _ in titleBar.isPaneToggleButtonVisible = (sender as! ToggleSwitch).isOn }

                // Upstream's /Assets/Tiles/GalleryIcon.ico: the app icon from the resource bundle
                let icon: ImageIconSource = root.requireElement("TitleBarIcon")
                icon.imageSource = sampleImage("SwiftWinUIGallery", type: "ico")
                """,
            options: options,
            stretches: true,
            wire: { root in
                let titleBar: TitleBar = root.requireElement("TitleBarControl")
                let titleBox: TextBox = options.requireElement("TitleBox")
                let subtitleBox: TextBox = options.requireElement("SubtitleBox")
                let backButtonToggle: ToggleSwitch = options.requireElement("BackButtonToggle")
                let paneToggle: ToggleSwitch = options.requireElement("PaneToggle")

                titleBox.textChanged.addHandler { sender, _ in titleBar.title = (sender as! TextBox).text }
                subtitleBox.textChanged.addHandler { sender, _ in titleBar.subtitle = (sender as! TextBox).text }
                backButtonToggle.toggled.addHandler { sender, _ in titleBar.isBackButtonVisible = (sender as! ToggleSwitch).isOn }
                paneToggle.toggled.addHandler { sender, _ in titleBar.isPaneToggleButtonVisible = (sender as! ToggleSwitch).isOn }

                let icon: ImageIconSource = root.requireElement("TitleBarIcon")
                icon.imageSource = sampleImage("SwiftWinUIGallery", type: "ico")
            })
    }

    private static func dragRegions() -> ControlExample {
        ControlExample(
            header: tr("TitleBar drag regions"),
            xaml: """
                <StackPanel MaxWidth="560" Orientation="Vertical" Spacing="12">
                    <TextBlock HorizontalAlignment="Center" TextAlignment="Center" TextWrapping="WrapWholeWords"
                               Text="Drag regions can only be observed on a real window. Click the button below to open a sample window where you can toggle TitleBar.IsDragRegion on a status badge and call RecomputeDragRegions() after dynamic content changes."/>
                    <Button Name="ShowWindow" HorizontalAlignment="Center" Content="Show window" Style="{StaticResource AccentButtonStyle}"/>
                </StackPanel>
                """,
            swift: """
                let showWindow = try XamlReader.load(xaml) as! Button

                showWindow.click.addHandler { _, _ in
                    try? dragRegionsWindow().activate()
                }

                // dragRegionsWindow(): upstream's TitleBarDragRegionsWindow
                window.extendsContentIntoTitleBar = true
                window.appWindow.titleBar.preferredHeightOption = .tall
                try? window.setTitleBar(titleBar)

                // Pick a value for the badge in the title bar
                radioButtons.selectionChanged.addHandler { sender, _ in
                    switch (sender as! RadioButtons).selectedIndex {
                    case 1: try? TitleBar.setIsDragRegion(statusBadge, true)   // always draggable
                    case 2: try? TitleBar.setIsDragRegion(statusBadge, false)  // always clickable
                    default: try? statusBadge.clearValue(TitleBar.isDragRegionProperty)   // back to default: the framework decides
                    }
                }

                // After adding or removing elements in TitleBar.Content, ask the framework to recompute the drag regions
                try? titleBar.recomputeDragRegions()
                """,
            stretches: true,
            wire: { root in
                let showWindow = try root.findName("ShowWindow") as! Button
                showWindow.click.addHandler { _, _ in
                    try? dragRegionsWindow().activate()
                }
            })
    }

    private static func endToEnd() -> ControlExample {
        ControlExample(
            header: tr("End to end TitleBar sample"),
            xaml: """
                <StackPanel MaxWidth="560" Orientation="Vertical" Spacing="12">
                    <TextBlock HorizontalAlignment="Center" TextAlignment="Center" TextWrapping="WrapWholeWords"
                               Text="Click the button below to see an end to end sample of a TitleBar in an new window, binding some of its properties to the NavigationView and navigation frame."/>
                    <Button Name="ShowWindow" HorizontalAlignment="Center" Content="Show window" Style="{StaticResource AccentButtonStyle}"/>
                </StackPanel>
                """,
            swift: """
                let showWindow = try XamlReader.load(xaml) as! Button

                showWindow.click.addHandler { _, _ in
                    try? titleBarWindow().activate()
                }

                // titleBarWindow(): upstream's TitleBarWindow. Extend the content into the title bar and hide the default title bar
                window.extendsContentIntoTitleBar = true
                window.appWindow.titleBar.preferredHeightOption = .tall
                try? window.setTitleBar(titleBar)

                // The window's XAML: <TitleBar Name="titleBar" IsPaneToggleButtonVisible="True" ...>
                // The title bar, the NavigationView and the frame all handle each other's events, so each handler looks the others up
                // by name: capturing them would close a cycle between them.
                navFrame.navigated.addHandler { sender, args in
                    let frame = sender as! Frame
                    (args?.content as? Page)?.content = samplePage(boxedInt32(args?.parameter) ?? 1)
                    let bar: TitleBar = frame.requireElement("titleBar")
                    bar.isBackButtonVisible = frame.canGoBack   // upstream binds IsBackButtonVisible to navFrame.CanGoBack
                }
                navView.selectionChanged.addHandler { sender, args in
                    let view = sender!
                    let page = pageNumber(of: args!.selectedItem as! NavigationViewItem)
                    view.header = "Sample Page \\(page)"
                    let frame: Frame = view.requireElement("navFrame")
                    _ = try? frame.navigate(samplePageType, page)
                }
                titleBar.backRequested.addHandler { sender, _ in
                    let frame: Frame = sender!.requireElement("navFrame")
                    _ = try? frame.goBack()
                }
                titleBar.paneToggleRequested.addHandler { sender, _ in
                    let view: NavigationView = sender!.requireElement("navView")
                    view.isPaneOpen.toggle()
                }
                navView.selectedItem = navView.menuItems[0]
                """,
            stretches: true,
            wire: { root in
                let showWindow = try root.findName("ShowWindow") as! Button
                showWindow.click.addHandler { _, _ in
                    try? titleBarWindow().activate()
                }
            })
    }

    /// 上游的 TitleBarDragRegionsWindow。
    private static func dragRegionsWindow() -> Window {
        let root: Grid = App.context.requireXaml(withString: dragRegionsWindowXAML)
        let window = sampleWindow(content: root)
        window.title = "TitleBar drag regions sample"
        window.extendsContentIntoTitleBar = true
        window.appWindow.titleBar.preferredHeightOption = .tall
        let titleBar: TitleBar = root.requireElement("titleBar")
        try? window.setTitleBar(titleBar)
        setSampleWindowIcon(window)
        let icon: ImageIconSource = root.requireElement("Icon")
        icon.imageSource = sampleImage("SwiftWinUIGallery", type: "ico")

        let statusBadge: Button = root.requireElement("StatusBadge")
        let rightHeaderPanel: StackPanel = root.requireElement("RightHeaderPanel")
        let radios: RadioButtons = root.requireElement("BadgeIsDragRegionRadios")
        let statusText: TextBlock = root.requireElement("StatusText")
        let toggleExtraButton: Button = root.requireElement("ToggleExtraButton")
        let recomputeDragRegions: Button = root.requireElement("RecomputeDragRegions")

        radios.selectionChanged.addHandler { sender, _ in
            switch (sender as! RadioButtons).selectedIndex {
            case 1: try? TitleBar.setIsDragRegion(statusBadge, true)
            case 2: try? TitleBar.setIsDragRegion(statusBadge, false)
            default: try? statusBadge.clearValue(TitleBar.isDragRegionProperty)
            }
        }
        statusBadge.click.addHandler { _, _ in
            // TitleBar.IsDragRegion 为 true 时指针一动就被框架拿去拖窗口；原地不动的单击仍会触发 Click（WinAppSDK 2.7 实测）
            statusText.text = "Status badge clicked"
        }
        toggleExtraButton.click.addHandler { _, _ in
            // The extra button goes in front of the status badge, so two children mean it is there
            if rightHeaderPanel.children.size == 1 {
                let extra = Button()
                extra.content = "Extra"
                extra.verticalAlignment = .center
                rightHeaderPanel.children.insertAt(0, extra)
                statusText.text = "Added a Button to TitleBar.Content. Call RecomputeDragRegions() to refresh drag regions."
            } else {
                rightHeaderPanel.children.removeAt(0)
                statusText.text = "Removed the Button. Call RecomputeDragRegions() to refresh drag regions."
            }
        }
        recomputeDragRegions.click.addHandler { _, _ in
            try? titleBar.recomputeDragRegions()
            statusText.text = "RecomputeDragRegions() called."
        }
        return window
    }

    /// 上游的 TitleBarWindow：标题栏的返回键和窗格开关接到 NavigationView，内容是一个导航到示例页的 Frame。
    private static func titleBarWindow() -> Window {
        let root: Grid = App.context.requireXaml(withString: titleBarWindowXAML)
        let window = sampleWindow(content: root)
        window.title = "TitleBarWindow"
        window.extendsContentIntoTitleBar = true
        window.appWindow.titleBar.preferredHeightOption = .tall
        let titleBar: TitleBar = root.requireElement("titleBar")
        try? window.setTitleBar(titleBar)
        setSampleWindowIcon(window)
        let icon: ImageIconSource = root.requireElement("Icon")
        icon.imageSource = sampleImage("SwiftWinUIGallery", type: "ico")

        let navView: NavigationView = root.requireElement("navView")
        let navFrame: Frame = root.requireElement("navFrame")

        // The title bar, the NavigationView and the frame all handle each other's events, so each handler looks the others up
        // by name: capturing them would close a cycle between them.
        navFrame.navigated.addHandler { sender, args in
            let frame = sender as! Frame
            (args?.content as? WinUI.Page)?.content = samplePage(boxedInt32(args?.parameter) ?? 1)
            let bar: TitleBar = frame.requireElement("titleBar")
            bar.isBackButtonVisible = frame.canGoBack
        }
        navView.selectionChanged.addHandler { sender, args in
            let view = sender!
            let page = pageNumber(of: args!.selectedItem as! NavigationViewItem)
            view.header = "Sample Page \(page)"
            let frame: Frame = view.requireElement("navFrame")
            _ = try? frame.navigate(samplePageType, page)
        }
        titleBar.backRequested.addHandler { sender, _ in
            let frame: Frame = sender!.requireElement("navFrame")
            _ = try? frame.goBack()
        }
        titleBar.paneToggleRequested.addHandler { sender, _ in
            let view: NavigationView = sender!.requireElement("navView")
            view.isPaneOpen.toggle()
        }
        // 上游在构造函数里把 SelectedItem 设成第一个菜单项，第一次 SelectionChanged 由此触发
        navView.selectedItem = navView.menuItems[0]
        return window
    }

    /// 菜单项的 Tag 是 "SamplePage1"…，末位是示例页的编号（同上游取子串的最后一位）。
    private static func pageNumber(of item: NavigationViewItem) -> Int32 {
        Int32((boxedString(item.tag) ?? "1").last?.wholeNumberValue ?? 1)
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let configurationOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="240" Orientation="Vertical" Spacing="12">
            <TextBox Name="TitleBox" Header="Title" Text="WinUI Gallery"/>
            <TextBox Name="SubtitleBox" Header="Subtitle" Text="Preview"/>
            <ToggleSwitch Name="BackButtonToggle" Header="IsBackButtonVisible" IsOn="False"/>
            <ToggleSwitch Name="PaneToggle" Header="IsPaneToggleButtonVisible" IsOn="False"/>
        </StackPanel>
        """

    private static let dragRegionsWindowXAML = """
        <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
              RowDefinitions="Auto,*">
            <TitleBar Name="titleBar" Title="Drag regions" Subtitle="Try dragging the window">
                <TitleBar.Resources>
                    <HorizontalAlignment x:Key="TitleBarContentHorizontalAlignment">Stretch</HorizontalAlignment>
                </TitleBar.Resources>
                <TitleBar.IconSource>
                    <ImageIconSource Name="Icon"/>
                </TitleBar.IconSource>
                <TitleBar.Content>
                    <Grid ColumnSpacing="8" HorizontalAlignment="Stretch" ColumnDefinitions="*,Auto">
                        <AutoSuggestBox MaxWidth="580" HorizontalAlignment="Stretch" VerticalAlignment="Center" PlaceholderText="Search..."
                                        QueryIcon="Find"/>
                        <StackPanel Name="RightHeaderPanel" Grid.Column="1" Orientation="Horizontal" Spacing="8" VerticalAlignment="Center">
                            <Button Name="StatusBadge" VerticalAlignment="Center" Content="Status" Style="{StaticResource AccentButtonStyle}"/>
                        </StackPanel>
                    </Grid>
                </TitleBar.Content>
            </TitleBar>
            <ScrollViewer Grid.Row="1" Padding="32,24">
                <StackPanel MaxWidth="640" Spacing="16">
                    <TextBlock Style="{ThemeResource SubtitleTextBlockStyle}" Text="Custom drag regions"/>
                    <TextBlock TextWrapping="WrapWholeWords">
                        Try dragging the window from different parts of the title bar.
                        Interactive controls (like the search box) are automatically excluded from the drag region by the new default
                        behavior in Windows App SDK 2.1.
                    </TextBlock>
                    <TextBlock Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Status badge: TitleBar.IsDragRegion"/>
                    <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" TextWrapping="WrapWholeWords"
                               Text="Pick a value for the badge in the title bar."/>
                    <RadioButtons Name="BadgeIsDragRegionRadios" SelectedIndex="0">
                        <x:String>Unset (framework decides — clickable, since Button is interactive)</x:String>
                        <x:String>True (always draggable — overrides the framework default)</x:String>
                        <x:String>False (always clickable)</x:String>
                    </RadioButtons>
                    <TextBlock Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Dynamic content"/>
                    <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" TextWrapping="WrapWholeWords"
                               Text="When you add or remove elements in TitleBar.Content at runtime, call RecomputeDragRegions() to refresh."/>
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <Button Name="ToggleExtraButton" Content="Toggle extra title bar button"/>
                        <Button Name="RecomputeDragRegions" Content="RecomputeDragRegions()"/>
                    </StackPanel>
                    <TextBlock Name="StatusText" Foreground="{ThemeResource TextFillColorSecondaryBrush}" TextWrapping="WrapWholeWords"/>
                </StackPanel>
            </ScrollViewer>
        </Grid>
        """

    private static let titleBarWindowXAML = """
        <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
              RowDefinitions="Auto,*">
            <TitleBar Name="titleBar" Title="WinUI Gallery" Subtitle="TitleBar sample" IsPaneToggleButtonVisible="True">
                <TitleBar.Resources>
                    <HorizontalAlignment x:Key="TitleBarContentHorizontalAlignment">Stretch</HorizontalAlignment>
                </TitleBar.Resources>
                <TitleBar.IconSource>
                    <ImageIconSource Name="Icon"/>
                </TitleBar.IconSource>
                <TitleBar.RightHeader>
                    <PersonPicture Width="30" Height="30" Initials="JD"/>
                </TitleBar.RightHeader>
                <TitleBar.Content>
                    <AutoSuggestBox MaxWidth="580" HorizontalAlignment="Stretch" VerticalAlignment="Center" PlaceholderText="Search..."
                                    QueryIcon="Find"/>
                </TitleBar.Content>
            </TitleBar>
            <NavigationView Name="navView" Grid.Row="1" IsBackButtonVisible="Collapsed" IsPaneToggleButtonVisible="False"
                            IsSettingsVisible="False">
                <NavigationView.MenuItems>
                    <NavigationViewItem Content="Menu Item1" Icon="Play" Tag="SamplePage1"/>
                    <NavigationViewItem Content="Menu Item2" Icon="Save" Tag="SamplePage2"/>
                    <NavigationViewItem Content="Menu Item3" Icon="Refresh" Tag="SamplePage3"/>
                    <NavigationViewItem Content="Menu Item4" Icon="Download" Tag="SamplePage4"/>
                </NavigationView.MenuItems>
                <Frame Name="navFrame"/>
            </NavigationView>
        </Grid>
        """
}
