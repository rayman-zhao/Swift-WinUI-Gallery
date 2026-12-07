import RsUI
import WinUI
import WindowsFoundation

// 上游 SampleSupport/SamplePages 的示例页，导航类的示例（Frame、NavigationView、SelectorBar、TabView）导航到它们。
// Frame.Navigate 按类型名经 XAML 元数据激活页面，这个应用没有 XAML 编译器、没有自己类型的元数据；内置的 Page 有：
// 每次导航都激活一个 Page，页面内容在 navigated 事件里按 parameter 给出。

/// 内置的 Page 类型，Frame 能靠框架自己的元数据激活它。
public let samplePageType = TypeName(name: "Microsoft.UI.Xaml.Controls.Page", kind: .metadata)

/// 导航参数是示例页的编号：1…6 同上游的 SamplePage1…6，0 是 SampleSettingsPage。
public func samplePage(_ number: Int32) -> FrameworkElement {
    App.context.requireXaml(withString: pageXAML(number))
}

/// 代码里新建的 Frame，装着编号对应的示例页。XAML 里的 Frame 在 navigated 事件里给出内容，见各示例。
public func samplePageFrame(_ number: Int32) -> Frame {
    let frame = Frame()
    frame.navigated.addHandler { _, args in
        (args?.content as? WinUI.Page)?.content = samplePage(boxedInt32(args?.parameter) ?? number)
    }
    _ = try? frame.navigate(samplePageType, number)
    return frame
}

private func pageXAML(_ number: Int32) -> String {
    switch number {
    case 0: settingsPageXAML
    case 2: page2XAML
    case 3: page3XAML
    case 4: page4XAML
    case 5: page5XAML
    case 6: page6XAML
    default: page1XAML
    }
}

// 上游的 TileHeight 资源（150）直接写在各处。
private let page1XAML = """
    <ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
        <Grid ColumnDefinitions="Auto,*,*" RowDefinitions="Auto,Auto,Auto,*">
            <Grid Grid.Row="1" Grid.Column="1" MinHeight="150" Margin="6" Background="DarkGray"/>
            <Grid Grid.Row="1" Grid.Column="2" MinHeight="150" Margin="6" Background="LightGray"/>
            <Grid Grid.Row="2" Grid.Column="1" MinHeight="150" Margin="6" Background="LightGray"/>
            <Grid Grid.Row="2" Grid.Column="2" MinHeight="150" Margin="6" Background="DarkGray"/>
            <Grid
                Name="SourceElement"
                Grid.Row="1"
                Grid.RowSpan="2"
                Grid.Column="0"
                MinWidth="250"
                MinHeight="150"
                Margin="5"
                Background="{ThemeResource SystemAccentColor}"/>
            <Grid Grid.Row="3" Grid.ColumnSpan="3" Margin="6,12">
                <TextBlock
                    Style="{ThemeResource BodyTextBlockStyle}"
                    Text="Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum."
                    TextWrapping="WrapWholeWords"/>
            </Grid>
        </Grid>
    </ScrollViewer>
    """

private let page2XAML = """
    <ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
        <Grid ColumnDefinitions="Auto,*" RowDefinitions="Auto,Auto">
            <Grid
                Name="DestinationElement"
                Grid.Row="1"
                Grid.Column="0"
                Width="150"
                Height="200"
                MinHeight="150"
                Margin="12"
                VerticalAlignment="Top"
                Background="{ThemeResource SystemAccentColor}"/>
            <StackPanel Name="ContentPanel" Grid.Row="1" Grid.Column="1" MinHeight="200" Margin="12">
                <TextBlock
                    Margin="0,0,0,12"
                    Style="{ThemeResource TitleTextBlockStyle}"
                    Text="Lorem ipsum dolor sit amet, consectetur adipiscing elit"
                    TextWrapping="WrapWholeWords"/>
                <TextBlock Text="Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum." TextWrapping="WrapWholeWords"/>
            </StackPanel>
        </Grid>
    </ScrollViewer>
    """

private let page3XAML = """
    <ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
        <Grid ColumnDefinitions="2*,*,*" RowDefinitions="Auto,Auto,Auto,*">
            <Grid Grid.Row="1" Grid.RowSpan="2" Grid.Column="0" MinHeight="150" Margin="5" Background="LightGray"/>
            <Grid Grid.Row="1" Grid.Column="1" MinHeight="150" Margin="5" Background="DarkGray"/>
            <Grid Grid.Row="2" Grid.Column="1" MinHeight="150" Margin="5" Background="Gray"/>
            <Grid Grid.Row="1" Grid.Column="2" MinHeight="150" Margin="5" Background="LightGray"/>
            <Grid Grid.Row="2" Grid.Column="2" MinHeight="150" Margin="5" Background="DarkGray"/>
            <Grid Grid.Row="3" Grid.ColumnSpan="3" Margin="5">
                <TextBlock Text="Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum." TextWrapping="WrapWholeWords"/>
            </Grid>
        </Grid>
    </ScrollViewer>
    """

private let page4XAML = """
    <ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
        <StackPanel>
            <Grid ColumnDefinitions="2*,*,*" RowDefinitions="Auto">
                <Grid Grid.Row="1" Grid.RowSpan="2" Grid.Column="0" MinHeight="150" Margin="5" Background="DarkSalmon"/>
                <Grid Grid.Row="1" Grid.Column="1" MinHeight="150" Margin="5" Background="DarkRed"/>
                <Grid Grid.Row="1" Grid.Column="2" MinHeight="150" Margin="5" Background="LightCoral"/>
            </Grid>
            <Grid ColumnDefinitions="*,*,2*" RowDefinitions="Auto,Auto,*">
                <Grid Grid.Row="1" Grid.Column="1" MinHeight="150" Margin="5" Background="DarkRed"/>
                <Grid Grid.Row="1" Grid.Column="0" MinHeight="150" Margin="5" Background="LightCoral"/>
                <Grid Grid.Row="1" Grid.Column="2" MinHeight="150" Margin="5" Background="IndianRed"/>
                <Grid Grid.Row="2" Grid.ColumnSpan="3" Margin="5">
                    <TextBlock Text="Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum." TextWrapping="WrapWholeWords"/>
                </Grid>
            </Grid>
        </StackPanel>
    </ScrollViewer>
    """

private let page5XAML = """
    <ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
        <Grid ColumnDefinitions="1*,1*,4*" RowDefinitions="Auto,Auto,Auto,Auto">
            <Grid Grid.Row="0" Grid.Column="0" MinHeight="150" Margin="5" Background="Khaki"/>
            <Grid Grid.Row="0" Grid.Column="1" MinHeight="150" Margin="5" Background="DarkKhaki"/>
            <Ellipse Grid.Row="0" Grid.Column="2" Width="150" Height="150" Fill="DarkSeaGreen"/>
            <Ellipse Grid.Row="1" Grid.ColumnSpan="2" Width="75" Height="75" Fill="MediumSeaGreen"/>
            <Grid Grid.Row="1" Grid.Column="2" MinHeight="150" Margin="5" Background="DarkOliveGreen"/>
            <Grid Grid.Row="3" Grid.ColumnSpan="3" Margin="5">
                <TextBlock Text="Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum." TextWrapping="WrapWholeWords"/>
            </Grid>
        </Grid>
    </ScrollViewer>
    """

private let page6XAML = """
    <ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
        <Grid ColumnDefinitions="1*,1*,4*" RowDefinitions="Auto,Auto,Auto,Auto">
            <Ellipse Grid.Row="0" Grid.Column="0" Width="20" Height="20" Fill="MediumTurquoise"/>
            <Ellipse Grid.Row="0" Grid.Column="1" Width="50" Height="50" Fill="SteelBlue"/>
            <Grid Grid.Row="0" Grid.Column="2" MinHeight="150" Margin="5" Background="SkyBlue"/>
            <Ellipse Grid.Row="1" Grid.Column="0" Width="50" Height="50" Fill="PowderBlue"/>
            <Ellipse Grid.Row="1" Grid.Column="1" Width="20" Height="20" Fill="MediumTurquoise"/>
            <Grid Grid.Row="1" Grid.Column="2" MinHeight="150" Margin="5" Background="SteelBlue"/>
            <Grid Grid.Row="3" Grid.ColumnSpan="3" Margin="5">
                <TextBlock Text="Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum." TextWrapping="WrapWholeWords"/>
            </Grid>
        </Grid>
    </ScrollViewer>
    """

private let settingsPageXAML = """
    <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
        <TextBlock
            HorizontalAlignment="Center"
            VerticalAlignment="Center"
            Style="{StaticResource TitleTextBlockStyle}"
            Text="Sample Settings Page"/>
    </Grid>
    """
