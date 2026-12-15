import ControlsModule
import RsUI
import UWP
import WinUI

/// CounterControl：自定义（模板化）控件，对应上游 Samples/CustomUserControls/CounterControl。
/// 上游的 Count、Mode 是依赖属性、默认样式在 Generic.xaml 里；没有绑定引擎时依赖属性没有增益，这里是带 didSet 的存储属性，
/// 模板在构造时直接赋给 Template。
private final class CounterControl: Control, @unchecked Sendable {
    enum Mode {
        case increment, decrement
    }

    var count = 0 {
        didSet { updateCount() }
    }
    var mode = Mode.increment {
        didSet { updateButtonText() }
    }

    private var countText: TextBlock?
    private var actionButton: Button?

    nonisolated override init() {
        super.init()
        MainActor.assumeIsolated {
            isTabStop = false
            template = try! XamlReader.load(Self.defaultTemplate) as? ControlTemplate
        }
    }

    override func onApplyTemplate() throws {
        try super.onApplyTemplate()
        countText = try getTemplateChild("CountText") as? TextBlock
        actionButton = try getTemplateChild("ActionButton") as? Button

        actionButton?.click.addHandler { [weak self] _, _ in
            guard let self else { return }
            count = mode == .increment ? count + 1 : count - 1
        }
        updateButtonText()
        updateCount()
    }

    private func updateCount() {
        countText?.text = "\(count)"
        if let countText {
            try? FrameworkElementAutomationPeer.fromElement(countText)?.raiseAutomationEvent(.liveRegionChanged)
        }
    }

    private func updateButtonText() {
        let text = mode == .increment ? "Increase" : "Decrease"
        actionButton?.content = text
        if let actionButton {
            try? AutomationProperties.setName(actionButton, "\(text) counter")
        }
    }

    private static let defaultTemplate = """
        <ControlTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <!--  ControlTemplate defines the structure of CounterControl  -->
            <StackPanel HorizontalAlignment="Left" Spacing="8">
                <TextBlock Name="CountText" FontSize="20" Text="0" HorizontalAlignment="Center"
                           AutomationProperties.LiveSetting="Polite" AutomationProperties.Name="Counter value"/>
                <Button Name="ActionButton" Content="Increase" HorizontalAlignment="Center" Width="100"/>
            </StackPanel>
        </ControlTemplate>
        """
}

/// ValidatedPasswordBox：对应上游 Samples/CustomUserControls/ValidatedPasswordBox。
/// 上游把校验信息写成 RichTextBlock 的行内元素（InlineUIContainer 放图标），InlineUIContainer 没有投影，这里每条信息是一行 StackPanel。
/// 页面经 isValidChanged 得知 IsValid 变化（上游是 IsEnabled="{x:Bind PasswordInput.IsValid, Mode=OneWay}"）。
private final class ValidatedPasswordBox: Control, @unchecked Sendable {
    var password = "" {
        didSet { updateValidationMessages() }
    }

    private(set) var isValid = false {
        didSet {
            if oldValue != isValid { isValidChanged?(isValid) }
        }
    }
    var isValidChanged: ((Bool) -> Void)?

    var minLength = 8 {
        didSet { updateValidationMessages() }
    }
    var header = "" {
        didSet { passwordInput?.header = header }
    }
    var placeholderText = "" {
        didSet { passwordInput?.placeholderText = placeholderText }
    }

    private var passwordInput: PasswordBox?
    private var validationMessages: StackPanel?

    nonisolated override init() {
        super.init()
        MainActor.assumeIsolated {
            isTabStop = false
            template = try! XamlReader.load(Self.defaultTemplate) as? ControlTemplate
        }
    }

    override func onApplyTemplate() throws {
        try super.onApplyTemplate()
        passwordInput = try getTemplateChild("PasswordInput") as? PasswordBox
        validationMessages = try getTemplateChild("ValidationMessages") as? StackPanel

        passwordInput?.header = header
        passwordInput?.placeholderText = placeholderText
        passwordInput?.passwordChanged.addHandler { [weak self] sender, _ in
            self?.password = (sender as! PasswordBox).password
        }
        validationMessages?.actualThemeChanged.addHandler { [weak self] _, _ in
            self?.updateValidationMessages()
        }
        updateValidationMessages()
    }

    private func updateValidationMessages() {
        let hasMinLength = password.count >= minLength
        let hasUppercase = password.contains { $0.isUppercase }
        let hasNumber = password.contains { $0.isNumber }
        isValid = hasMinLength && hasUppercase && hasNumber

        guard let validationMessages else { return }
        validationMessages.children.clear()
        validationMessages.visibility = password.isEmpty ? .collapsed : .visible
        guard !password.isEmpty else { return }

        if isValid {
            addValidationLine("Password is valid", icon: "\u{E930}", critical: false, to: validationMessages)
        } else {
            if !hasUppercase { addValidationLine("Missing uppercase", icon: "\u{EA39}", critical: true, to: validationMessages) }
            if !hasNumber { addValidationLine("Missing number", icon: "\u{EA39}", critical: true, to: validationMessages) }
            if !hasMinLength { addValidationLine("Too short!", icon: "\u{EA39}", critical: true, to: validationMessages) }
        }
        try? FrameworkElementAutomationPeer.fromElement(validationMessages)?.raiseAutomationEvent(.liveRegionChanged)
    }

    // Critical is red and valid is green, each with a light and a dark value.
    private func addValidationLine(_ message: String, icon: String, critical: Bool, to messages: StackPanel) {
        let rgb: (UInt8, UInt8, UInt8) =
            critical
            ? (actualTheme == .light ? (196, 43, 28) : (255, 153, 164))
            : (actualTheme == .light ? (15, 123, 15) : (108, 203, 95))
        let brush = SolidColorBrush(Color(a: 255, r: rgb.0, g: rgb.1, b: rgb.2))

        let glyph = FontIcon()
        glyph.glyph = icon
        glyph.fontSize = 14
        glyph.foreground = brush
        let text = TextBlock()
        text.text = message
        text.foreground = brush
        text.textWrapping = .wrap
        let row = StackPanel()
        row.orientation = .horizontal
        row.spacing = 4
        row.children.append(glyph)
        row.children.append(text)
        messages.children.append(row)
    }

    private static let defaultTemplate = """
        <ControlTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <StackPanel Spacing="4">
                <PasswordBox Name="PasswordInput"/>
                <!--  Upstream lists the messages as inlines of a RichTextBlock  -->
                <StackPanel Name="ValidationMessages" AutomationProperties.LiveSetting="Polite" Visibility="Collapsed"/>
            </StackPanel>
        </ControlTemplate>
        """
}

/// TemperatureConverterControl：对应上游 Samples/CustomUserControls/TemperatureConverterControl。
/// 上游的 XAML 里是 IsEnabled="{x:Bind HasText(InputTextBox.Text), Mode=OneWay}"，这里由 InputTextBox 的 TextChanged 决定按钮状态。
private final class TemperatureConverterControl: UserControl, @unchecked Sendable {
    private var inputTextBox: TextBox!
    private var convertButton: Button!
    private var resultTextBlock: TextBlock!

    nonisolated override init() {
        super.init()
        MainActor.assumeIsolated {
            isTabStop = false
            let view = try! XamlReader.load(Self.contentXAML) as! StackPanel
            content = view
            inputTextBox = try! view.findName("InputTextBox") as! TextBox
            convertButton = try! view.findName("ConvertButton") as! Button
            resultTextBlock = try! view.findName("ResultTextBlock") as! TextBlock

            inputTextBox.textChanged.addHandler { [weak self] sender, _ in
                let text = (sender as! TextBox).text
                self?.convertButton.isEnabled = !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            }
            convertButton.click.addHandler { [weak self] _, _ in
                self?.convert()
            }
        }
    }

    private func convert() {
        if let celsius = Double(inputTextBox.text.trimmingCharacters(in: .whitespaces)) {
            resultTextBlock.text = String(format: "Fahrenheit: %.2f°F", (celsius * 9 / 5) + 32)
        } else {
            resultTextBlock.text = "Invalid input!"
        }
    }

    private static let contentXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
            <TextBox Name="InputTextBox" Header="Enter Temperature in Celsius" Width="200" PlaceholderText="Celsius"/>
            <Button Name="ConvertButton" Content="Convert to Fahrenheit" Width="200" IsEnabled="False"/>
            <TextBlock Name="ResultTextBlock" FontWeight="SemiBold"/>
        </StackPanel>
        """
}

/// CustomUserControls 的示例，对应上游 Samples/CustomUserControls/CustomUserControlsPage.xaml。
/// 三个控件上游分别定义在 Generic.xaml + 代码后置里，这里都是 Swift 类：模板和内容是类里的标记字符串。
enum CustomUserControlsSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [counterControl(), passwordBox(), temperatureConverter()]
    }

    private static func counterControl() -> ControlExample {
        ControlExample(
            header: tr("Counter Control with Increment/Decrement Mode"),
            prose: """
                <StackPanel Spacing="8">
                    <TextBlock AutomationProperties.HeadingLevel="Level2" Style="{ThemeResource SubtitleTextBlockStyle}" Text="Custom (templated) control"/>
                    <RichTextBlock>
                        <Paragraph>
                            <Run Text="A custom control is a reusable component that derives from the"/>
                            <Run FontFamily="Consolas" Text="Control"/>
                            <Run Text="class. It provides flexibility through"/>
                            <Run FontWeight="SemiBold" Text="ControlTemplates"/>
                            <Run Text="and supports"/>
                            <Run FontWeight="SemiBold" Text="styling and theming."/>
                        </Paragraph>
                    </RichTextBlock>

                    <RichTextBlock>
                        <Paragraph>• Encapsulation: custom controls encapsulate behavior and UI logic, making them reusable across different projects.</Paragraph>
                        <Paragraph>• Theming: they support light and dark themes through theme resources.</Paragraph>
                    </RichTextBlock>

                    <RichTextBlock>
                        <Paragraph FontWeight="SemiBold">Key points</Paragraph>
                        <Paragraph>
                            <Run Text="• Use"/>
                            <Run FontFamily="Consolas" Text="Generic.xaml"/>
                            <Run Text="file or a new"/>
                            <Run FontFamily="Consolas" Text="ResourceDictionary"/>
                            <Run Text="to define the default style of a custom control."/>
                        </Paragraph>
                        <Paragraph>
                            <Run Text="• Override"/>
                            <Run FontFamily="Consolas" Text="OnApplyTemplate()"/>
                            <Run Text="to interact with template parts."/>
                        </Paragraph>
                        <Paragraph>
                            <Run Text="• Use"/>
                            <Run FontFamily="Consolas" Text="DependencyProperty"/>
                            <Run Text="for properties that support data binding."/>
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            swift: #"""
                final class CounterControl: Control, @unchecked Sendable {
                    enum Mode { case increment, decrement }

                    // Without a binding engine a DependencyProperty adds nothing: didSet plays the role of its changed callback.
                    var count = 0 {
                        didSet { updateCount() }
                    }
                    var mode = Mode.increment {
                        didSet { updateButtonText() }
                    }

                    private var countText: TextBlock?
                    private var actionButton: Button?

                    nonisolated override init() {
                        super.init()
                        MainActor.assumeIsolated {
                            // Upstream's default style (IsTabStop and the template) lives in Generic.xaml; the template is
                            // assigned directly.
                            isTabStop = false
                            template = try! XamlReader.load("""
                                <ControlTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                                    <!--  ControlTemplate defines the structure of CounterControl  -->
                                    <StackPanel HorizontalAlignment="Left" Spacing="8">
                                        <TextBlock Name="CountText" FontSize="20" Text="0" HorizontalAlignment="Center"
                                                   AutomationProperties.LiveSetting="Polite" AutomationProperties.Name="Counter value"/>
                                        <Button Name="ActionButton" Content="Increase" HorizontalAlignment="Center" Width="100"/>
                                    </StackPanel>
                                </ControlTemplate>
                                """) as! ControlTemplate
                        }
                    }

                    // Runs when the template is applied; the parts it names are looked up here
                    override func onApplyTemplate() throws {
                        try super.onApplyTemplate()
                        countText = try getTemplateChild("CountText") as? TextBlock
                        actionButton = try getTemplateChild("ActionButton") as? Button

                        actionButton?.click.addHandler { [weak self] _, _ in
                            guard let self else { return }
                            count = mode == .increment ? count + 1 : count - 1
                        }
                        updateButtonText()
                        updateCount()
                    }

                    private func updateCount() {
                        countText?.text = "\(count)"
                        if let countText {
                            // Tell screen readers that the value changed
                            try? FrameworkElementAutomationPeer.fromElement(countText)?.raiseAutomationEvent(.liveRegionChanged)
                        }
                    }

                    private func updateButtonText() {
                        let text = mode == .increment ? "Increase" : "Decrease"
                        actionButton?.content = text
                        if let actionButton {
                            try? AutomationProperties.setName(actionButton, "\(text) counter")
                        }
                    }
                }

                let panel = StackPanel()
                panel.orientation = .horizontal
                panel.spacing = 8
                for mode in [CounterControl.Mode.increment, .decrement] {
                    let counter = CounterControl()
                    counter.mode = mode
                    panel.children.append(counter)
                }
                """#,
            make: {
                let panel = StackPanel()
                panel.orientation = .horizontal
                panel.spacing = 8
                for mode in [CounterControl.Mode.increment, .decrement] {
                    let counter = CounterControl()
                    counter.mode = mode
                    panel.children.append(counter)
                }
                return panel
            })
    }

    private static func passwordBox() -> ControlExample {
        ControlExample(
            header: tr("Basic Custom Password Box with Validation"),
            swift: #"""
                final class ValidatedPasswordBox: Control, @unchecked Sendable {
                    var password = "" {
                        didSet { updateValidationMessages() }
                    }

                    // Read by the page: upstream binds the Submit button's IsEnabled to IsValid.
                    private(set) var isValid = false {
                        didSet {
                            if oldValue != isValid { isValidChanged?(isValid) }
                        }
                    }
                    var isValidChanged: ((Bool) -> Void)?

                    var minLength = 8 {
                        didSet { updateValidationMessages() }
                    }
                    var header = "" {
                        didSet { passwordInput?.header = header }
                    }
                    var placeholderText = "" {
                        didSet { passwordInput?.placeholderText = placeholderText }
                    }

                    private var passwordInput: PasswordBox?
                    private var validationMessages: StackPanel?

                    nonisolated override init() {
                        super.init()
                        MainActor.assumeIsolated {
                            isTabStop = false
                            template = try! XamlReader.load("""
                                <ControlTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                                    <StackPanel Spacing="4">
                                        <PasswordBox Name="PasswordInput"/>
                                        <!--  Upstream lists the messages as inlines of a RichTextBlock  -->
                                        <StackPanel Name="ValidationMessages" AutomationProperties.LiveSetting="Polite" Visibility="Collapsed"/>
                                    </StackPanel>
                                </ControlTemplate>
                                """) as! ControlTemplate
                        }
                    }

                    override func onApplyTemplate() throws {
                        try super.onApplyTemplate()
                        passwordInput = try getTemplateChild("PasswordInput") as? PasswordBox
                        validationMessages = try getTemplateChild("ValidationMessages") as? StackPanel

                        passwordInput?.header = header
                        passwordInput?.placeholderText = placeholderText
                        passwordInput?.passwordChanged.addHandler { [weak self] sender, _ in
                            self?.password = (sender as! PasswordBox).password
                        }
                        validationMessages?.actualThemeChanged.addHandler { [weak self] _, _ in
                            self?.updateValidationMessages()
                        }
                        updateValidationMessages()
                    }

                    // Updates the validation messages from the current password
                    private func updateValidationMessages() {
                        let hasMinLength = password.count >= minLength
                        let hasUppercase = password.contains { $0.isUppercase }
                        let hasNumber = password.contains { $0.isNumber }
                        isValid = hasMinLength && hasUppercase && hasNumber

                        guard let validationMessages else { return }
                        validationMessages.children.clear()
                        validationMessages.visibility = password.isEmpty ? .collapsed : .visible
                        guard !password.isEmpty else { return }

                        // InlineUIContainer (the icon between the runs of upstream's RichTextBlock) is not projected:
                        // each message is a row with the icon next to the text.
                        if isValid {
                            addValidationLine("Password is valid", icon: "\u{E930}", critical: false, to: validationMessages)
                        } else {
                            if !hasUppercase { addValidationLine("Missing uppercase", icon: "\u{EA39}", critical: true, to: validationMessages) }
                            if !hasNumber { addValidationLine("Missing number", icon: "\u{EA39}", critical: true, to: validationMessages) }
                            if !hasMinLength { addValidationLine("Too short!", icon: "\u{EA39}", critical: true, to: validationMessages) }
                        }
                        try? FrameworkElementAutomationPeer.fromElement(validationMessages)?.raiseAutomationEvent(.liveRegionChanged)
                    }

                    // Critical is red and valid is green, each with a light and a dark value.
                    private func addValidationLine(_ message: String, icon: String, critical: Bool, to messages: StackPanel) {
                        let rgb: (UInt8, UInt8, UInt8) =
                            critical
                            ? (actualTheme == .light ? (196, 43, 28) : (255, 153, 164))
                            : (actualTheme == .light ? (15, 123, 15) : (108, 203, 95))
                        let brush = SolidColorBrush(Color(a: 255, r: rgb.0, g: rgb.1, b: rgb.2))

                        let glyph = FontIcon()
                        glyph.glyph = icon
                        glyph.fontSize = 14
                        glyph.foreground = brush
                        let text = TextBlock()
                        text.text = message
                        text.foreground = brush
                        text.textWrapping = .wrap
                        let row = StackPanel()
                        row.orientation = .horizontal
                        row.spacing = 4
                        row.children.append(glyph)
                        row.children.append(text)
                        messages.children.append(row)
                    }
                }

                let panel = StackPanel()
                panel.spacing = 8

                let passwordInput = ValidatedPasswordBox()
                passwordInput.minLength = 8
                passwordInput.width = 240
                passwordInput.horizontalAlignment = .left
                passwordInput.header = "Password"
                passwordInput.placeholderText = "Enter password..."

                let submit = Button()
                submit.content = "Submit"
                submit.width = 240
                submit.style = Application.current.resources?.lookup("AccentButtonStyle") as? Style
                submit.isEnabled = false

                // Upstream: IsEnabled="{x:Bind PasswordInput.IsValid, Mode=OneWay}"
                passwordInput.isValidChanged = { submit.isEnabled = $0 }

                panel.children.append(passwordInput)
                panel.children.append(submit)
                """#,
            make: {
                let panel = StackPanel()
                panel.spacing = 8

                let passwordInput = ValidatedPasswordBox()
                passwordInput.minLength = 8
                passwordInput.width = 240
                passwordInput.horizontalAlignment = .left
                passwordInput.header = "Password"
                passwordInput.placeholderText = "Enter password..."

                let submit = Button()
                submit.content = "Submit"
                submit.width = 240
                submit.style = Application.current.resources?.lookup("AccentButtonStyle") as? Style
                submit.isEnabled = false
                passwordInput.isValidChanged = { submit.isEnabled = $0 }

                panel.children.append(passwordInput)
                panel.children.append(submit)
                return panel
            })
    }

    private static func temperatureConverter() -> ControlExample {
        ControlExample(
            header: tr("Temperature Converter UserControl example"),
            prose: """
                <StackPanel Spacing="8">
                    <TextBlock AutomationProperties.HeadingLevel="Level2" Style="{ThemeResource SubtitleTextBlockStyle}" Text="UserControl"/>
                    <RichTextBlock>
                        <Paragraph>
                            <Run Text="A UserControl is a reusable component that combines existing controls and logic into a cohesive unit. It allows for encapsulation of functionality and a consistent design across multiple instances."/>
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            swift: #"""
                final class TemperatureConverterControl: UserControl, @unchecked Sendable {
                    private var inputTextBox: TextBox!
                    private var convertButton: Button!
                    private var resultTextBlock: TextBlock!

                    nonisolated override init() {
                        super.init()
                        MainActor.assumeIsolated {
                            isTabStop = false
                            let view = try! XamlReader.load("""
                                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
                                    <TextBox Name="InputTextBox" Header="Enter Temperature in Celsius" Width="200" PlaceholderText="Celsius"/>
                                    <Button Name="ConvertButton" Content="Convert to Fahrenheit" Width="200" IsEnabled="False"/>
                                    <TextBlock Name="ResultTextBlock" FontWeight="SemiBold"/>
                                </StackPanel>
                                """) as! StackPanel
                            content = view
                            inputTextBox = try! view.findName("InputTextBox") as! TextBox
                            convertButton = try! view.findName("ConvertButton") as! Button
                            resultTextBlock = try! view.findName("ResultTextBlock") as! TextBlock

                            // Upstream: IsEnabled="{x:Bind HasText(InputTextBox.Text), Mode=OneWay}"
                            inputTextBox.textChanged.addHandler { [weak self] sender, _ in
                                let text = (sender as! TextBox).text
                                self?.convertButton.isEnabled = !text.isEmpty
                            }
                            convertButton.click.addHandler { [weak self] _, _ in
                                self?.convert()
                            }
                        }
                    }

                    private func convert() {
                        if let celsius = Double(inputTextBox.text.trimmingCharacters(in: .whitespaces)) {
                            resultTextBlock.text = String(format: "Fahrenheit: %.2f°F", (celsius * 9 / 5) + 32)
                        } else {
                            resultTextBlock.text = "Invalid input!"
                        }
                    }
                }

                let temperatureConverter = TemperatureConverterControl()
                """#,
            make: {
                TemperatureConverterControl()
            })
    }
}
