import ControlsModule
import RsUI
import UWP
import WinAppSDK
import WinUI

/// SplitButton 的示例，对应上游 Samples/SplitButton/SplitButtonPage.xaml。
enum SplitButtonSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            textColor(),
            withText(),
        ]
    }

    /// 上游的 RichEditBox 放在选项栏里：点色块改选中文字的颜色，点按钮主体把当前颜色套到选区。
    /// 色块的尺寸上游写在 GridView 的隐式 Style 里；XamlReader 加载的内容里 GridView 的项吃不到隐式样式，这里逐个写明。
    private static func textColor() -> ControlExample {
        let editor = RichEditBox()
        editor.width = 240
        editor.minHeight = 96
        editor.placeholderText = "Type something here"
        let green = Color(a: 0xFF, r: 0, g: 128, b: 0)
        editor.document.selection.characterFormat.foregroundColor = green
        try? editor.document.setText(
            .none,
            "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Tempor commodo ullamcorper a lacus."
        )

        return ControlExample(
            header: tr("A SplitButton controlling text color in a RichEditBox"),
            xaml: """
                <SplitButton
                    Name="ColorButton"
                    Padding="0"
                    VerticalAlignment="Top"
                    AutomationProperties.Name="Font color">
                    <Border Name="CurrentColor" Width="32" Height="32" Background="Green" CornerRadius="4,0,0,4"/>
                    <SplitButton.Flyout>
                        <Flyout Placement="Bottom">
                            <GridView Name="Swatches" IsItemClickEnabled="True">
                                <GridView.ItemsPanel>
                                    <ItemsPanelTemplate>
                                        <ItemsWrapGrid MaximumRowsOrColumns="3" Orientation="Horizontal"/>
                                    </ItemsPanelTemplate>
                                </GridView.ItemsPanel>
                                <Rectangle AutomationProperties.Name="Red" Fill="Red" Width="32" Height="32" RadiusX="4" RadiusY="4"/>
                                <Rectangle AutomationProperties.Name="Orange" Fill="Orange" Width="32" Height="32" RadiusX="4" RadiusY="4"/>
                                <Rectangle AutomationProperties.Name="Yellow" Fill="Yellow" Width="32" Height="32" RadiusX="4" RadiusY="4"/>
                                <Rectangle AutomationProperties.Name="Green" Fill="Green" Width="32" Height="32" RadiusX="4" RadiusY="4"/>
                                <Rectangle AutomationProperties.Name="Blue" Fill="Blue" Width="32" Height="32" RadiusX="4" RadiusY="4"/>
                                <Rectangle AutomationProperties.Name="Indigo" Fill="Indigo" Width="32" Height="32" RadiusX="4" RadiusY="4"/>
                                <Rectangle AutomationProperties.Name="Violet" Fill="Violet" Width="32" Height="32" RadiusX="4" RadiusY="4"/>
                                <Rectangle AutomationProperties.Name="Gray" Fill="Gray" Width="32" Height="32" RadiusX="4" RadiusY="4"/>
                            </GridView>
                        </Flyout>
                    </SplitButton.Flyout>
                </SplitButton>
                """,
            swift: """
                let button = try XamlReader.load(xaml) as! SplitButton
                let editor = RichEditBox()
                try editor.document.setText(.none, "Lorem ipsum dolor sit amet, ...")

                let swatches = try button.findName("Swatches") as! GridView
                swatches.itemClick.addHandler { _, args in
                    let swatch = args?.clickedItem as? Rectangle
                    if let color = (swatch?.fill as? SolidColorBrush)?.color {
                        editor.document.selection.characterFormat.foregroundColor = color
                    }
                }
                """,
            options: editor,
            wire: { root in
                let button = root as! SplitButton
                let swatches = try button.findName("Swatches") as! GridView
                let swatch = try button.findName("CurrentColor") as! Border
                var currentColor = green

                // 闭包继承 MainActor 隔离；这里不用嵌套函数，它在这个模块的默认隔离下不被推断为 MainActor。
                let pick = { (color: Color) in
                    editor.document.selection.characterFormat.foregroundColor = color
                    swatch.background = SolidColorBrush(color)
                    currentColor = color
                    _ = try? editor.focus(.keyboard)
                    // 上游在 ItemClick 里直接关 Flyout 会撞上 microsoft-ui-xaml#6350，延迟 10 ms 再关。
                    Task {
                        try? await Task.sleep(for: .milliseconds(10))
                        try? button.flyout?.hide()
                    }
                }
                swatches.itemClick.addHandler { _, args in
                    if let rectangle = args?.clickedItem as? Rectangle,
                        let color = (rectangle.fill as? SolidColorBrush)?.color
                    {
                        pick(color)
                    }
                }
                button.click.addHandler { _, _ in
                    editor.document.selection.characterFormat.foregroundColor = currentColor
                }
                editor.textChanged.addHandler { _, _ in
                    if editor.document.selection.characterFormat.foregroundColor != currentColor {
                        editor.document.selection.characterFormat.foregroundColor = currentColor
                    }
                }
            })
    }

    /// 上游这里只在点色块时收起 Flyout。
    private static func withText() -> ControlExample {
        ControlExample(
            header: tr("A SplitButton with text"),
            xaml: """
                <SplitButton
                    Name="TextButton"
                    Padding="5"
                    VerticalAlignment="Top"
                    AutomationProperties.Name="Font color with text"
                    Content="Choose color">
                    <SplitButton.Flyout>
                        <Flyout Placement="Bottom">
                            <VariableSizedWrapGrid Name="SwatchGrid" MaximumRowsOrColumns="3" Orientation="Horizontal">
                                <VariableSizedWrapGrid.Resources>
                                    <Style TargetType="Button">
                                        <Setter Property="Padding" Value="0"/>
                                        <Setter Property="MinWidth" Value="0"/>
                                        <Setter Property="MinHeight" Value="0"/>
                                        <Setter Property="Margin" Value="6"/>
                                        <Setter Property="CornerRadius" Value="{StaticResource ControlCornerRadius}"/>
                                    </Style>
                                    <Style TargetType="Rectangle">
                                        <Setter Property="Width" Value="32"/>
                                        <Setter Property="Height" Value="32"/>
                                        <Setter Property="RadiusX" Value="4"/>
                                        <Setter Property="RadiusY" Value="4"/>
                                    </Style>
                                </VariableSizedWrapGrid.Resources>
                                <Button AutomationProperties.Name="Red"><Rectangle Fill="Red"/></Button>
                                <Button AutomationProperties.Name="Orange"><Rectangle Fill="Orange"/></Button>
                                <Button AutomationProperties.Name="Yellow"><Rectangle Fill="Yellow"/></Button>
                                <Button AutomationProperties.Name="Green"><Rectangle Fill="Green"/></Button>
                                <Button AutomationProperties.Name="Blue"><Rectangle Fill="Blue"/></Button>
                                <Button AutomationProperties.Name="Indigo"><Rectangle Fill="Indigo"/></Button>
                                <Button AutomationProperties.Name="Violet"><Rectangle Fill="Violet"/></Button>
                                <Button AutomationProperties.Name="Gray"><Rectangle Fill="Gray"/></Button>
                                <Button AutomationProperties.Name="Black"><Rectangle Fill="Black"/></Button>
                            </VariableSizedWrapGrid>
                        </Flyout>
                    </SplitButton.Flyout>
                </SplitButton>
                """,
            swift: """
                let button = try XamlReader.load(xaml) as! SplitButton
                let swatches = try button.findName("SwatchGrid") as! VariableSizedWrapGrid
                for case let swatch as Button in swatches.children {
                    swatch.click.addHandler { _, _ in
                        try? button.flyout?.hide()
                    }
                }
                """,
            wire: { root in
                let button = root as! SplitButton
                let swatches = try button.findName("SwatchGrid") as! VariableSizedWrapGrid
                for case let swatch as Button in swatches.children {
                    swatch.click.addHandler { _, _ in
                        try? button.flyout?.hide()
                    }
                }
            })
    }
}
