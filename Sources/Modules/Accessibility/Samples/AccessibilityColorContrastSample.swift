import ControlsModule
import Foundation
import RsUI
import UWP
import WinAppSDK
import WinUI

/// AccessibilityColorContrast 的示例，对应上游 Samples/AccessibilityColorContrast/AccessibilityColorContrastPage.xaml。
/// 上游这一页没有 ControlExample：说明文字和一个对比度计算器直接排在页面上，这里计算器放进一张没有标题的示例卡片。
/// 上游的 InlineColorPicker 是应用自己的控件（标题、带颜色选择器浮出控件的拆分按钮、十六进制文本框），这里在 XAML 里展开成标记；
/// 页面根网格的 GalleryTileGridStyle 是应用级资源，展开成属性（高对比度下的取值同 Design 的 Color 页没有带）。
/// 和上游的两处小差别：文本框初始显示 #FFFFFF，不是上游字符串替换留下的 #FFFF；#AARRGGBB 按前两位是透明度解析（上游取前六位当 RGB）。
enum AccessibilityColorContrastSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [colorContrastChecker()]
    }

    private static func colorContrastChecker() -> ControlExample {
        ControlExample(
            header: "",
            prose: """
                <StackPanel Spacing="12">
                    <RichTextBlock>
                        <Paragraph>
                            Accessibility is about building experiences that make your Windows application usable by people of all abilities.
                            For more information about designing accessible apps:
                            <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/accessibility/accessibility-overview">Accessibility overview</Hyperlink>.<LineBreak/>
                            <LineBreak/>
                            To ensure optimal accessibility and usability, apps should strive to use high-contrast and easy-to-read color combinations
                            for text and its background. Not only will this benefit users with lower visual acuity, but this will also ensure visibility
                            and legibility under a wide range of lighting conditions, screens, and device settings.<LineBreak/>
                            <LineBreak/>
                            Check out the <Hyperlink NavigateUri="https://accessibilityinsights.io/">Accessibility Insights</Hyperlink>
                            app to help you find and fix accessibility issues in your Windows apps.
                        </Paragraph>
                    </RichTextBlock>
                    <TextBlock Margin="0,20,0,0" Style="{ThemeResource SubtitleTextBlockStyle}" AutomationProperties.HeadingLevel="Level2"
                               Text="Color Contrast Checker"/>
                    <TextBlock Margin="0,0,0,10" Style="{ThemeResource BodyTextBlockStyle}" TextWrapping="Wrap"
                               Text="Use this tool to calculate the contrast ratio of two colors and measure them against the Web Content Accessibility Guidelines (WCAG)."/>
                </StackPanel>
                """,
            xaml: """
                <Grid xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Padding="8" ColumnSpacing="8" RowSpacing="8"
                      Background="{ThemeResource SolidBackgroundFillColorBaseBrush}" BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                      BorderThickness="1" CornerRadius="{StaticResource OverlayCornerRadius}">
                    <Grid.Resources>
                        <SolidColorBrush x:Key="TextBrush" Color="Black"/>
                        <SolidColorBrush x:Key="BackgroundBrush" Color="White"/>
                    </Grid.Resources>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                    </Grid.ColumnDefinitions>

                    <!--  Text color  -->
                    <Grid Name="TextColorPicker" Grid.RowSpan="2" ColumnSpacing="2" Margin="12,12,0,12">
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                        </Grid.RowDefinitions>
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="Auto"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>
                        <TextBlock Margin="0,0,0,12" VerticalAlignment="Bottom" Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Text Color"/>
                        <SplitButton Name="TextButton" Grid.Row="1" Padding="0" VerticalAlignment="Stretch" AutomationProperties.Name="Text Color">
                            <Rectangle Name="TextPreview" Fill="{StaticResource TextBrush}" VerticalAlignment="Stretch" MinHeight="30" Width="40"/>
                            <SplitButton.Flyout>
                                <Flyout>
                                    <ColorPicker Name="TextPicker" IsMoreButtonVisible="False" IsHexInputVisible="False"
                                                 IsColorChannelTextInputVisible="False"/>
                                </Flyout>
                            </SplitButton.Flyout>
                        </SplitButton>
                        <TextBox Name="TextHex" Grid.Column="1" Grid.Row="1" MinWidth="120" HorizontalAlignment="Stretch" Margin="4,0,0,0"
                                 AutomationProperties.Name="Text Color" Text="#000000"/>
                    </Grid>

                    <!--  Background color  -->
                    <Grid Name="BackgroundColorPicker" Grid.RowSpan="2" Grid.Column="1" ColumnSpacing="2" Margin="12,12,0,12">
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                        </Grid.RowDefinitions>
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="Auto"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>
                        <TextBlock Margin="0,0,0,12" VerticalAlignment="Bottom" Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Background Color"/>
                        <SplitButton Name="BackgroundButton" Grid.Row="1" Padding="0" VerticalAlignment="Stretch" AutomationProperties.Name="Background Color">
                            <Rectangle Name="BackgroundPreview" Fill="{StaticResource BackgroundBrush}" VerticalAlignment="Stretch" MinHeight="30" Width="40"/>
                            <SplitButton.Flyout>
                                <Flyout>
                                    <ColorPicker Name="BackgroundPicker" IsMoreButtonVisible="False" IsHexInputVisible="False"
                                                 IsColorChannelTextInputVisible="False"/>
                                </Flyout>
                            </SplitButton.Flyout>
                        </SplitButton>
                        <TextBox Name="BackgroundHex" Grid.Column="1" Grid.Row="1" MinWidth="120" HorizontalAlignment="Stretch" Margin="4,0,0,0"
                                 AutomationProperties.Name="Background Color" Text="#FFFFFF"/>
                    </Grid>

                    <TextBlock Grid.Column="3" Margin="12,0,0,0" VerticalAlignment="Center" Style="{ThemeResource BodyStrongTextBlockStyle}"
                               Text="Contrast Ratio" TextWrapping="WrapWholeWords"/>
                    <TextBlock Name="ContrastRatioPresenter" Grid.Row="1" Grid.Column="3" Margin="12,-4,0,0" Style="{ThemeResource SubtitleTextBlockStyle}"
                               Text="21:1"/>

                    <Grid Grid.Row="2" Grid.ColumnSpan="4" MinHeight="300" Margin="12,0,12,12" CornerRadius="{StaticResource ControlCornerRadius}">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>

                        <!--  Status Checks  -->
                        <Grid Padding="8" Background="{ThemeResource ControlFillColorDefaultBrush}" ColumnSpacing="8" RowSpacing="16">
                            <Grid.RowDefinitions>
                                <RowDefinition Height="*"/>
                                <RowDefinition Height="*"/>
                                <RowDefinition Height="*"/>
                            </Grid.RowDefinitions>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="Auto"/>
                                <ColumnDefinition Width="Auto"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>

                            <Grid Margin="12,0,0,0">
                                <Ellipse Name="NormalTextCheckEllipse" Width="30" Height="30" Fill="{ThemeResource SystemFillColorSuccess}"/>
                                <FontIcon Name="NormalTextCheckIcon" Foreground="White" Glyph="&#xE73E;"/>
                            </Grid>
                            <TextBlock Name="NormalTextCheckResult" Grid.Column="1" Width="40" VerticalAlignment="Center"
                                       Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Pass"/>
                            <StackPanel Grid.Column="2" Padding="0,0,12,0" VerticalAlignment="Center">
                                <TextBlock FontWeight="Bold" Text="Regular text" TextWrapping="WrapWholeWords"/>
                                <TextBlock Text="Requires at least 4.5:1" TextWrapping="WrapWholeWords"/>
                            </StackPanel>

                            <Grid Grid.Row="1" Margin="12,0,0,0">
                                <Ellipse Name="LargeTextCheckEllipse" Width="30" Height="30" Fill="{ThemeResource SystemFillColorSuccess}"/>
                                <FontIcon Name="LargeTextCheckIcon" Foreground="White" Glyph="&#xE73E;"/>
                            </Grid>
                            <TextBlock Name="LargeTextCheckResult" Grid.Row="1" Grid.Column="1" Width="40" VerticalAlignment="Center"
                                       Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Pass"/>
                            <StackPanel Grid.Row="1" Grid.Column="2" Padding="0,0,12,0" VerticalAlignment="Center">
                                <TextBlock FontWeight="Bold" Text="Large text (14 pt. bold or 18pt. regular)" TextWrapping="WrapWholeWords"/>
                                <TextBlock Text="Requires at least 3:1" TextWrapping="WrapWholeWords"/>
                            </StackPanel>

                            <Grid Grid.Row="2" Margin="10,0,0,0">
                                <Ellipse Name="ComponentsCheckEllipse" Width="30" Height="30" VerticalAlignment="Center"
                                         Fill="{ThemeResource SystemFillColorSuccess}"/>
                                <FontIcon Name="ComponentsCheckIcon" Foreground="White" Glyph="&#xE73E;"/>
                            </Grid>
                            <TextBlock Name="ComponentsCheckResult" Grid.Row="2" Grid.Column="1" Width="40" VerticalAlignment="Center"
                                       Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Pass"/>
                            <StackPanel Grid.Row="2" Grid.Column="2" Padding="0,0,10,0" VerticalAlignment="Center">
                                <TextBlock FontWeight="Bold" Text="Graphical objects and UI components" TextWrapping="WrapWholeWords"/>
                                <TextBlock Text="Requires at least 3:1" TextWrapping="WrapWholeWords"/>
                            </StackPanel>
                        </Grid>

                        <!--  Preview  -->
                        <Grid Grid.Column="1" Padding="8" Background="{StaticResource BackgroundBrush}">
                            <Grid.RowDefinitions>
                                <RowDefinition Height="*"/>
                                <RowDefinition Height="*"/>
                                <RowDefinition Height="*"/>
                            </Grid.RowDefinitions>

                            <TextBlock Padding="12,0,12,0" VerticalAlignment="Center" Foreground="{StaticResource TextBrush}"
                                       Text="The quick brown fox jumped over the lazy fox." TextWrapping="WrapWholeWords"/>

                            <StackPanel Grid.Row="1" Padding="12,0,12,0" VerticalAlignment="Center">
                                <TextBlock FontSize="14" FontWeight="Bold" Foreground="{StaticResource TextBrush}"
                                           Text="The quick brown fox jumped over the lazy fox." TextWrapping="WrapWholeWords"/>
                                <TextBlock FontSize="18" Foreground="{StaticResource TextBrush}" Text="The quick brown fox jumped over the lazy fox."
                                           TextWrapping="WrapWholeWords"/>
                            </StackPanel>

                            <StackPanel Grid.Row="2" Padding="12,0,12,0" VerticalAlignment="Center" Orientation="Horizontal" Spacing="8">
                                <Grid>
                                    <Rectangle Width="30" Height="30" Fill="{StaticResource TextBrush}" RadiusX="4" RadiusY="4"/>
                                    <FontIcon Foreground="White" Glyph="&#xE73E;"/>
                                </Grid>
                                <Grid>
                                    <Rectangle Width="50" Height="30" Fill="{StaticResource TextBrush}" RadiusX="15" RadiusY="50"/>
                                    <Ellipse Width="15" Height="15" Margin="0,0,5,0" HorizontalAlignment="Right" VerticalAlignment="Center" Fill="White"/>
                                </Grid>
                                <FontIcon FontSize="20" Foreground="{StaticResource TextBrush}" Glyph="&#xE735;"/>
                            </StackPanel>
                        </Grid>
                    </Grid>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid

                // The preview shares two brushes; changing their Color updates every element that uses them
                let textBrush = root.resources.lookup("TextBrush") as! SolidColorBrush
                let backgroundBrush = root.resources.lookup("BackgroundBrush") as! SolidColorBrush
                let contrastRatioPresenter = try root.findName("ContrastRatioPresenter") as! TextBlock
                var checks: [(ellipse: Ellipse, icon: FontIcon, result: TextBlock, minimum: Double)] = []
                for (name, minimum) in [("NormalText", 4.5), ("LargeText", 3.0), ("Components", 3.0)] {
                    let ellipse = try root.findName("\\(name)CheckEllipse") as! Ellipse
                    let icon = try root.findName("\\(name)CheckIcon") as! FontIcon
                    let result = try root.findName("\\(name)CheckResult") as! TextBlock
                    checks.append((ellipse: ellipse, icon: icon, result: result, minimum: minimum))
                }

                // The ratio is rounded to two decimals; each check passes at its WCAG threshold
                let recalc = {
                    let ratio = contrastRatio(textBrush.color, backgroundBrush.color)
                    contrastRatioPresenter.text = ratioText(ratio) + ":1"
                    for check in checks {
                        let passed = ratio >= check.minimum
                        check.ellipse.fill = SolidColorBrush(passed ? Colors.darkGreen : Colors.darkRed)
                        check.icon.glyph = passed ? "\\u{E73E}" : "\\u{E711}"
                        check.result.text = passed ? "Pass" : "Fail"
                    }
                }

                for (prefix, brush) in [("Text", textBrush), ("Background", backgroundBrush)] {
                    let preview = try root.findName("\\(prefix)Preview") as! Rectangle
                    let button = try root.findName("\\(prefix)Button") as! SplitButton
                    let picker = try root.findName("\\(prefix)Picker") as! ColorPicker
                    let hex = try root.findName("\\(prefix)Hex") as! TextBox
                    let flyout = button.flyout as! Flyout

                    // The flyout starts from the current color every time it opens
                    flyout.opened.addHandler { _, _ in picker.color = brush.color }
                    picker.colorChanged.addHandler { _, args in
                        guard let args else { return }
                        hex.text = hexText(args.newColor)
                    }
                    // Only a valid #RRGGBB takes effect; other input is ignored
                    hex.textChanged.addHandler { sender, _ in
                        guard let color = color(fromHex: (sender as! TextBox).text) else { return }
                        brush.color = color
                        preview.fill = brush
                        recalc()
                    }
                }

                // Contrast ratio: https://www.w3.org/WAI/GL/wiki/Contrast_ratio
                func contrastRatio(_ first: Color, _ second: Color) -> Double {
                    let one = relativeLuminance(first)
                    let two = relativeLuminance(second)
                    return (max(one, two) + 0.05) / (min(one, two) + 0.05)
                }

                // Relative luminance: https://www.w3.org/WAI/GL/wiki/Relative_luminance
                func relativeLuminance(_ color: Color) -> Double {
                    func channel(_ value: UInt8) -> Double {
                        let srgb = Double(value) / 255
                        return srgb <= 0.04045 ? srgb / 12.92 : pow((srgb + 0.055) / 1.055, 2.4)
                    }
                    return 0.2126 * channel(color.r) + 0.7152 * channel(color.g) + 0.0722 * channel(color.b)
                }
                """,
            stretches: true,
            wire: { root in
                // 预览区里所有文字和图形共用两把画刷（上游绑定 InlineColorPicker 的 ColorBrush）
                let textBrush = root.resources.lookup("TextBrush") as! SolidColorBrush
                let backgroundBrush = root.resources.lookup("BackgroundBrush") as! SolidColorBrush
                let contrastRatioPresenter = try root.findName("ContrastRatioPresenter") as! TextBlock
                var checks: [(ellipse: Ellipse, icon: FontIcon, result: TextBlock, minimum: Double)] = []
                for (name, minimum) in [("NormalText", 4.5), ("LargeText", 3.0), ("Components", 3.0)] {
                    let ellipse = try root.findName("\(name)CheckEllipse") as! Ellipse
                    let icon = try root.findName("\(name)CheckIcon") as! FontIcon
                    let result = try root.findName("\(name)CheckResult") as! TextBlock
                    checks.append((ellipse: ellipse, icon: icon, result: result, minimum: minimum))
                }

                // 处理器不能捕获 root（和挂在它子孙上的事件成环），这里只收住要改的同级元素
                let recalc = {
                    let ratio = contrastRatio(textBrush.color, backgroundBrush.color)
                    contrastRatioPresenter.text = ratioText(ratio) + ":1"
                    for check in checks {
                        let passed = ratio >= check.minimum
                        check.ellipse.fill = SolidColorBrush(passed ? Colors.darkGreen : Colors.darkRed)
                        check.icon.glyph = passed ? "\u{E73E}" : "\u{E711}"
                        check.result.text = passed ? "Pass" : "Fail"
                    }
                }

                for (prefix, brush) in [("Text", textBrush), ("Background", backgroundBrush)] {
                    let preview = try root.findName("\(prefix)Preview") as! Rectangle
                    let button = try root.findName("\(prefix)Button") as! SplitButton
                    let picker = try root.findName("\(prefix)Picker") as! ColorPicker
                    let hex = try root.findName("\(prefix)Hex") as! TextBox
                    let flyout = button.flyout as! Flyout

                    // 浮出控件每次打开都从当前颜色开始选
                    flyout.opened.addHandler { _, _ in picker.color = brush.color }
                    picker.colorChanged.addHandler { _, args in
                        guard let args else { return }
                        hex.text = hexText(args.newColor)
                    }
                    // 选择器和文本框两条路都汇到这里：合法的 #RRGGBB 才生效，其它输入忽略
                    hex.textChanged.addHandler { sender, _ in
                        guard let color = color(fromHex: (sender as! TextBox).text) else { return }
                        brush.color = color
                        preview.fill = brush
                        recalc()
                    }
                }
            })
    }
}

// "#RRGGBB" 或 "#AARRGGBB" 的不透明颜色文本。
private func hexText(_ color: UWP.Color) -> String {
    String(format: "#%02X%02X%02X", color.r, color.g, color.b)
}

/// "#RRGGBB"（透明度固定）或 "#AARRGGBB" 转成颜色，其它输入返回 nil。
private func color(fromHex text: String) -> UWP.Color? {
    let digits = text.drop { $0 == "#" }
    guard digits.count == 6 || digits.count == 8, let value = UInt32(digits, radix: 16) else { return nil }
    let alpha = digits.count == 8 ? UInt8(truncatingIfNeeded: value >> 24) : 0xFF
    return UWP.Color(
        a: alpha,
        r: UInt8(truncatingIfNeeded: value >> 16),
        g: UInt8(truncatingIfNeeded: value >> 8),
        b: UInt8(truncatingIfNeeded: value)
    )
}

/// 同上游的 Math.Round(ratio, 2).ToString()：保留两位小数（四舍六入五取整），末尾的 0 不带。
private func ratioText(_ ratio: Double) -> String {
    let rounded = (ratio * 100).rounded(.toNearestOrEven) / 100
    return rounded == rounded.rounded() ? String(Int(rounded)) : String(rounded)
}

// 对比度：https://www.w3.org/WAI/GL/wiki/Contrast_ratio
private func contrastRatio(_ first: UWP.Color, _ second: UWP.Color) -> Double {
    let one = relativeLuminance(first)
    let two = relativeLuminance(second)
    return (max(one, two) + 0.05) / (min(one, two) + 0.05)
}

// 相对亮度：https://www.w3.org/WAI/GL/wiki/Relative_luminance
private func relativeLuminance(_ color: UWP.Color) -> Double {
    func channel(_ value: UInt8) -> Double {
        let srgb = Double(value) / 255
        return srgb <= 0.04045 ? srgb / 12.92 : pow((srgb + 0.055) / 1.055, 2.4)
    }
    return 0.2126 * channel(color.r) + 0.7152 * channel(color.g) + 0.0722 * channel(color.b)
}
