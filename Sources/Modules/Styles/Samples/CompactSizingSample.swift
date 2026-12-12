import ControlsModule
import RsUI
import WinUI
import WindowsFoundation

/// CompactSizing 的示例，对应上游 Samples/CompactSizing/CompactSizingPage.xaml 和 SampleSupport/SamplePages 里的两个尺寸页。
/// 上游在两个页面类之间导航，这个应用没有自己类型的元数据：Frame 每次导航激活一个内置的 Page，页面内容在 navigated 事件里
/// 按参数给出。切换时把离开那一页的输入带进新页面（上游的 CopyState）。
enum CompactSizingSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(header: "", xaml: supportedControlsXAML, stretches: true),
            sizing(),
        ]
    }

    private static func sizing() -> ControlExample {
        let options: RadioButtons = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("Compact Sizing for controls"),
            xaml: """
                <Frame Name="ContentFrame"/>
                """,
            swift: """
                let contentFrame = try XamlReader.load(xaml) as! Frame

                // The page's inputs, carried over to the page switched to
                var inputs = SizingInputs(first: "", last: "", password: "", confirmation: "", date: DateTime())
                // 1 is the standard page, 0 the compact one
                contentFrame.navigated.addHandler { _, args in
                    let panel: StackPanel = App.context.requireXaml(withString: sizingPageXAML(compact: boxedInt32(args?.parameter) == 0))
                    restoreInputs(inputs, to: panel)
                    (args?.content as? Page)?.content = panel
                }

                // Options: RadioButtons "Fluent Standard and Compact Sizing" (Standard, Compact)
                let sizing: RadioButtons = options
                sizing.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as! RadioButtons).selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard [0, 1].contains(index) else { return }
                    if let panel = (contentFrame.content as? Page)?.content as? StackPanel {
                        inputs = readInputs(panel)
                    }
                    _ = try? contentFrame.navigate(samplePageType, Int32(1 - index), SuppressNavigationTransitionInfo())
                }
                _ = try? contentFrame.navigate(samplePageType, 1, SuppressNavigationTransitionInfo())

                // The compact page's XAML. The standard page is the same without StackPanel.Resources and with Spacing="16":
                // <StackPanel Spacing="8">
                //     <StackPanel.Resources>
                //         <ResourceDictionary>
                //             <ResourceDictionary.MergedDictionaries>
                //                 <ResourceDictionary Source="ms-appx:///Microsoft.UI.Xaml/DensityStyles/Compact.xaml"/>
                //             </ResourceDictionary.MergedDictionaries>
                //             <Thickness x:Key="TextBoxTopHeaderMargin">0,2,0,2</Thickness>
                //             <Thickness x:Key="PasswordBoxTopHeaderMargin">0,2,0,2</Thickness>
                //         </ResourceDictionary>
                //     </StackPanel.Resources>
                //     <TextBlock FontSize="18" Text="Compact Size"/>
                //     <TextBox Name="FirstName" Header="First Name:"/>
                //     <TextBox Name="LastName" Header="Last Name:"/>
                //     <PasswordBox Name="Password" Header="Password:"/>
                //     <PasswordBox Name="ConfirmPassword" Header="Confirm Password:"/>
                //     <DatePicker Name="ChosenDate" Header="Pick a date"/>
                // </StackPanel>
                """,
            options: options,
            wire: { root in
                let contentFrame = root as! Frame
                // 页面的输入，切到另一页时带过去
                var inputs = SizingInputs(first: "", last: "", password: "", confirmation: "", date: DateTime())
                // 1 是标准尺寸页，0 是紧凑尺寸页
                contentFrame.navigated.addHandler { _, args in
                    let panel: StackPanel = App.context.requireXaml(withString: sizingPageXAML(compact: boxedInt32(args?.parameter) == 0))
                    restoreInputs(inputs, to: panel)
                    (args?.content as? WinUI.Page)?.content = panel
                }
                let sizing: RadioButtons = options
                sizing.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as! RadioButtons).selectedIndex)
                    // 鼠标点击会先以 -1 触发一次 SelectionChanged，然后才是新的选择
                    guard [0, 1].contains(index) else { return }
                    if let panel = (contentFrame.content as? WinUI.Page)?.content as? StackPanel {
                        inputs = readInputs(panel)
                    }
                    _ = try? contentFrame.navigate(samplePageType, Int32(1 - index), SuppressNavigationTransitionInfo())
                }
                _ = try? contentFrame.navigate(samplePageType, 1, SuppressNavigationTransitionInfo())
            })
    }

    /// 两个尺寸页的输入框内容，对应上游 CopyState 搬运的五个值。
    private typealias SizingInputs = (first: String, last: String, password: String, confirmation: String, date: DateTime)

    private static func readInputs(_ panel: StackPanel) -> SizingInputs {
        let firstName: TextBox = panel.requireElement("FirstName")
        let lastName: TextBox = panel.requireElement("LastName")
        let password: PasswordBox = panel.requireElement("Password")
        let confirmation: PasswordBox = panel.requireElement("ConfirmPassword")
        let chosenDate: DatePicker = panel.requireElement("ChosenDate")
        return SizingInputs(
            first: firstName.text, last: lastName.text, password: password.password, confirmation: confirmation.password,
            date: chosenDate.date)
    }

    private static func restoreInputs(_ inputs: SizingInputs, to panel: StackPanel) {
        let firstName: TextBox = panel.requireElement("FirstName")
        let lastName: TextBox = panel.requireElement("LastName")
        let password: PasswordBox = panel.requireElement("Password")
        let confirmation: PasswordBox = panel.requireElement("ConfirmPassword")
        let chosenDate: DatePicker = panel.requireElement("ChosenDate")
        firstName.text = inputs.first
        lastName.text = inputs.last
        password.password = inputs.password
        confirmation.password = inputs.confirmation
        chosenDate.date = inputs.date
    }

    /// 上游的 SampleStandardSizingPage（compact 为假）和 SampleCompactSizingPage：同一组控件，紧凑页多一份 Compact 资源字典、
    /// 间距更小。
    private static func sizingPageXAML(compact: Bool) -> String {
        var lines = [
            "<StackPanel xmlns=\"http://schemas.microsoft.com/winfx/2006/xaml/presentation\"",
            "          xmlns:x=\"http://schemas.microsoft.com/winfx/2006/xaml\"",
            "          Spacing=\"\(compact ? 8 : 16)\">",
        ]
        if compact {
            lines += [
                "    <StackPanel.Resources>",
                "        <ResourceDictionary>",
                "            <ResourceDictionary.MergedDictionaries>",
                "                <ResourceDictionary Source=\"ms-appx:///Microsoft.UI.Xaml/DensityStyles/Compact.xaml\"/>",
                "            </ResourceDictionary.MergedDictionaries>",
                "            <Thickness x:Key=\"TextBoxTopHeaderMargin\">0,2,0,2</Thickness>",
                "            <Thickness x:Key=\"PasswordBoxTopHeaderMargin\">0,2,0,2</Thickness>",
                "        </ResourceDictionary>",
                "    </StackPanel.Resources>",
            ]
        }
        lines += [
            "    <TextBlock FontSize=\"18\" Text=\"\(compact ? "Compact Size" : "Standard Size")\"/>",
            "    <TextBox Name=\"FirstName\" Header=\"First Name:\"/>",
            "    <TextBox Name=\"LastName\" Header=\"Last Name:\"/>",
            "    <PasswordBox Name=\"Password\" Header=\"Password:\"/>",
            "    <PasswordBox Name=\"ConfirmPassword\" Header=\"Confirm Password:\"/>",
            "    <DatePicker Name=\"ChosenDate\" Header=\"Pick a date\"/>",
            "</StackPanel>",
        ]
        return lines.joined(separator: "\n")
    }

    private static let supportedControlsXAML = """
        <RichTextBlock>
            <Paragraph>
                <Run FontWeight="SemiBold" Text="Controls that support compact styling:"/>
                <LineBreak/>
                <Run Text="• ListView"/>
                <LineBreak/>
                <Run Text="• TextBox"/>
                <LineBreak/>
                <Run Text="• PasswordBox"/>
                <LineBreak/>
                <Run Text="• AutoSuggestBox"/>
                <LineBreak/>
                <Run Text="• ComboBox"/>
                <LineBreak/>
                <Run Text="• DatePicker"/>
                <LineBreak/>
                <Run Text="• TimePicker"/>
                <LineBreak/>
                <Run Text="• TreeView"/>
                <LineBreak/>
                <Run Text="• NavigationView"/>
                <LineBreak/>
                <Run Text="• MenuBar"/>
            </Paragraph>
        </RichTextBlock>
        """

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <RadioButtons xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Header="Fluent Standard and Compact Sizing">
            <RadioButton Content="Standard" GroupName="ControlSize" IsChecked="True"/>
            <RadioButton Content="Compact" GroupName="ControlSize"/>
        </RadioButtons>
        """
}
