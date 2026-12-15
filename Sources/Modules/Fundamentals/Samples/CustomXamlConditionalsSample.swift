import ControlsModule
import RsUI
import WinUI

/// FeatureFlagCondition：上游的 IXamlCondition 实现（继承 DependencyObject，由 XAML 分析器在条件命名空间里调用 Evaluate）。
/// 分析器要经应用的 XAML 元数据提供程序解析条件的类型，这个应用没有；用 XamlReader 加载带条件命名空间的标记会直接崩溃。
/// 这里标记在加载前由开关拼出来。
private enum FeatureFlagCondition {
    static var featureFlags = ["NewExperience": true, "LegacyMode": false]

    static func evaluate(_ argument: String) -> Bool {
        featureFlags[argument] == true
    }
}

/// CustomXamlConditionals 的示例，对应上游 Samples/CustomXamlConditionals/CustomXamlConditionalsPage.xaml。
/// TODO: 上游用条件 XAML 命名空间（xmlns:newExp="…?cond:FeatureFlagCondition(NewExperience)"）和 IXamlCondition；
/// 投影里没有 IXamlCondition，而且分析器解析不了 Swift 类型，这里改为加载前按开关拼标记。
enum CustomXamlConditionalsSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [elements(), attributes(), setters()]
    }

    private static let prose = """
        <StackPanel Spacing="12">
            <InfoBar Title="Parse-time evaluation" IsClosable="False" IsOpen="True" Severity="Informational"
                     Message="IXamlCondition is parse-time only. The samples below were evaluated against the default flag values (NewExperience=true, LegacyMode=false). To see the other variant, change FeatureFlagCondition.FeatureFlags before InitializeComponent (typically in App.xaml.cs) and restart the app."/>
            <RichTextBlock>
                <Paragraph>
                    Upstream evaluates the conditions with IXamlCondition in a conditional XAML namespace, which the parser resolves through the app's XAML metadata.
                    Markup here is loaded from strings: the flags decide what goes into a string before XamlReader loads it.
                </Paragraph>
            </RichTextBlock>
        </StackPanel>
        """

    private static func elements() -> ControlExample {
        ControlExample(
            header: tr("Conditional elements"),
            prose: prose,
            swift: ##"""
                // Upstream's condition implements IXamlCondition and is named in a conditional XAML namespace:
                //   xmlns:newExp="http://schemas.microsoft.com/winfx/2006/xaml/presentation?cond:FeatureFlagCondition(NewExperience)"
                // The parser resolves the type through the app's XAML metadata, which this app does not provide; loading markup that
                // uses that namespace crashes XamlReader. The markup is assembled instead: the flags decide what goes into the string.
                enum FeatureFlagCondition {
                    // Read when markup is assembled; markup that is already loaded does not change.
                    static var featureFlags = ["NewExperience": true, "LegacyMode": false]

                    static func evaluate(_ argument: String) -> Bool {
                        featureFlags[argument] == true
                    }
                }

                // Each conditional element is one string; the flags decide which ones go into the markup.
                let infoBars = [
                    ("NewExperience", #"""
                        <InfoBar Title="New experience" IsClosable="False" IsOpen="True" Severity="Success"
                                 Message="This InfoBar is included because the 'NewExperience' flag was true when the page was parsed."/>
                        """#),
                    ("LegacyMode", #"""
                        <InfoBar Title="Legacy mode" IsClosable="False" IsOpen="True" Severity="Warning"
                                 Message="This InfoBar is included because the 'LegacyMode' flag was true when the page was parsed."/>
                        """#),
                ]
                let xaml = """
                    <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
                    \(infoBars.filter { FeatureFlagCondition.evaluate($0.0) }.map(\.1).joined(separator: "\n"))
                    </StackPanel>
                    """
                let root = try XamlReader.load(xaml) as! StackPanel
                """##,
            make: {
                let infoBars = [
                    (
                        "NewExperience",
                        #"""
                        <InfoBar Title="New experience" IsClosable="False" IsOpen="True" Severity="Success"
                                 Message="This InfoBar is included because the 'NewExperience' flag was true when the page was parsed."/>
                        """#
                    ),
                    (
                        "LegacyMode",
                        #"""
                        <InfoBar Title="Legacy mode" IsClosable="False" IsOpen="True" Severity="Warning"
                                 Message="This InfoBar is included because the 'LegacyMode' flag was true when the page was parsed."/>
                        """#
                    ),
                ]
                let xaml = """
                    <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
                    \(infoBars.filter { FeatureFlagCondition.evaluate($0.0) }.map(\.1).joined(separator: "\n"))
                    </StackPanel>
                    """
                return try! XamlReader.load(xaml) as! StackPanel
            })
    }

    private static func attributes() -> ControlExample {
        ControlExample(
            header: tr("Conditional attributes"),
            swift: ##"""
                // Upstream puts both attributes on the Button, each qualified with its conditional namespace
                // (newExp:Background and legacy:Background); at most one of them may be true.
                let background: String
                if FeatureFlagCondition.evaluate("NewExperience") {
                    background = ##" Background="#107C10""##
                } else if FeatureFlagCondition.evaluate("LegacyMode") {
                    background = ##" Background="#C42B1C""##
                } else {
                    background = ""
                }
                let xaml = """
                    <Button xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"\(background) Content="Background depends on the active flag" Foreground="White"/>
                    """
                let root = try XamlReader.load(xaml) as! Button
                """##,
            make: {
                let background: String
                if FeatureFlagCondition.evaluate("NewExperience") {
                    background = ##" Background="#107C10""##
                } else if FeatureFlagCondition.evaluate("LegacyMode") {
                    background = ##" Background="#C42B1C""##
                } else {
                    background = ""
                }
                let xaml = """
                    <Button xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"\(background) Content="Background depends on the active flag" Foreground="White"/>
                    """
                return try! XamlReader.load(xaml) as! Button
            })
    }

    private static func setters() -> ControlExample {
        ControlExample(
            header: tr("Conditional Setters in a Style"),
            swift: ##"""
                // Upstream qualifies each Setter with its conditional namespace (newExp:Setter, legacy:Setter).
                var setters = ""
                if FeatureFlagCondition.evaluate("NewExperience") {
                    setters += """
                            <Setter Property="FontWeight" Value="SemiBold"/>
                            <Setter Property="FontSize" Value="28"/>
                            """
                }
                if FeatureFlagCondition.evaluate("LegacyMode") {
                    setters += """
                            <Setter Property="FontWeight" Value="Normal"/>
                            <Setter Property="FontSize" Value="18"/>
                            """
                }
                let xaml = """
                    <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                        <StackPanel.Resources>
                            <Style x:Key="ConditionalHeadingStyle" TargetType="TextBlock">
                    \(setters)
                            </Style>
                        </StackPanel.Resources>
                        <TextBlock Style="{StaticResource ConditionalHeadingStyle}" Text="Heading styled with conditional Setters"/>
                    </StackPanel>
                    """
                let root = try XamlReader.load(xaml) as! StackPanel
                """##,
            make: {
                var setters = ""
                if FeatureFlagCondition.evaluate("NewExperience") {
                    setters += """
                        <Setter Property="FontWeight" Value="SemiBold"/>
                        <Setter Property="FontSize" Value="28"/>
                        """
                }
                if FeatureFlagCondition.evaluate("LegacyMode") {
                    setters += """
                        <Setter Property="FontWeight" Value="Normal"/>
                        <Setter Property="FontSize" Value="18"/>
                        """
                }
                let xaml = """
                    <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                        <StackPanel.Resources>
                            <Style x:Key="ConditionalHeadingStyle" TargetType="TextBlock">
                    \(setters)
                            </Style>
                        </StackPanel.Resources>
                        <TextBlock Style="{StaticResource ConditionalHeadingStyle}" Text="Heading styled with conditional Setters"/>
                    </StackPanel>
                    """
                return try! XamlReader.load(xaml) as! StackPanel
            })
    }
}
