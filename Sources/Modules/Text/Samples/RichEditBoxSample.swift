import ControlsModule
import Foundation
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

/// RichEditBox 的示例，对应上游 Samples/RichEditBox/RichEditBoxPage.xaml。
/// 文本 API（ITextDocument 等）在 WinAppSDK 的 Microsoft.UI.Text 投影里；TextConstants 与 UWP 模块里的 Windows.UI.Text.TextConstants 同名，所以带模块名。
/// MathML 代码上游用带语法高亮和复制按钮的 SampleCodePresenter 显示，这里同源码区，是一个等宽 TextBlock。
enum RichEditBoxSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            simple(),
            customMenu(),
            customEditor(),
            mathMode(),
            mathML(),
        ]
    }

    private static func simple() -> ControlExample {
        ControlExample(
            header: tr("A simple text editor using RichEditBox."),
            xaml: """
                <RichEditBox AutomationProperties.Name="simple text editor"/>
                """,
            stretches: true)
    }

    /// 上游的 Menu_Opening 先核对浮出控件的 Target 是这个框；两个浮出控件都是它自己的，包装对象之间也没有身份可比，这里不核对。
    private static func customMenu() -> ControlExample {
        ControlExample(
            header: tr("Customizing RichEditBox's CommandBarFlyout - Adding 'Share'"),
            xaml: """
                <RichEditBox Name="REBCustom" AutomationProperties.Name="editor with custom menu" Width="800" Height="200"/>
                """,
            swift: """
                let rebCustom = try XamlReader.load(xaml) as! RichEditBox

                let selectionFlyout = rebCustom.selectionFlyout as! CommandBarFlyout
                let contextFlyout = rebCustom.contextFlyout as! CommandBarFlyout
                let addShareButton = { (flyout: CommandBarFlyout?) in
                    let shareButton = AppBarButton()
                    shareButton.command = StandardUICommand(.share)
                    flyout?.primaryCommands.append(shareButton)
                }
                // A cleanup removes through the event object it came from, so that object has to stay alive with it
                var selectionOpening: EventCleanup?
                var contextOpening: EventCleanup?
                rebCustom.loaded.addHandler { _, _ in
                    // customize the menu that opens on text selection
                    selectionOpening = selectionFlyout.opening.addHandler { sender, _ in addShareButton(sender as? CommandBarFlyout) }
                    // also customize the context menu to match selection menu
                    contextOpening = contextFlyout.opening.addHandler { sender, _ in addShareButton(sender as? CommandBarFlyout) }
                }
                rebCustom.unloaded.addHandler { _, _ in
                    selectionOpening?.dispose()
                    contextOpening?.dispose()
                }
                """,
            wire: { root in
                let rebCustom = root as! RichEditBox

                let selectionFlyout = rebCustom.selectionFlyout as! CommandBarFlyout
                let contextFlyout = rebCustom.contextFlyout as! CommandBarFlyout
                let addShareButton = { (flyout: CommandBarFlyout?) in
                    let shareButton = AppBarButton()
                    shareButton.command = StandardUICommand(.share)
                    flyout?.primaryCommands.append(shareButton)
                }
                // A cleanup removes through the event object it came from, so that object has to stay alive with it
                var selectionOpening: EventCleanup?
                var contextOpening: EventCleanup?
                rebCustom.loaded.addHandler { _, _ in
                    // customize the menu that opens on text selection
                    selectionOpening = selectionFlyout.opening.addHandler { sender, _ in addShareButton(sender as? CommandBarFlyout) }
                    // also customize the context menu to match selection menu
                    contextOpening = contextFlyout.opening.addHandler { sender, _ in addShareButton(sender as? CommandBarFlyout) }
                }
                rebCustom.unloaded.addHandler { _, _ in
                    selectionOpening?.dispose()
                    contextOpening?.dispose()
                }
            })
    }

    // TODO: 上游 RelativePanel.Resources 的高对比度主题字典把 ButtonBackgroundPointerOver 指向 SystemColorHighlightColor，这里没有带。
    private static func customEditor() -> ControlExample {
        ControlExample(
            header: tr("A custom editor with RichEditBox."),
            xaml: """
                <RelativePanel Margin="0,0,0,20" HorizontalAlignment="Stretch">
                    <RelativePanel.Resources>
                        <Style TargetType="Button">
                            <Setter Property="BorderThickness" Value="0"/>
                            <Setter Property="Background" Value="Transparent"/>
                            <Setter Property="Margin" Value="0,0,8,0"/>
                        </Style>
                    </RelativePanel.Resources>
                    <Button Name="openFileButton" AutomationProperties.Name="Open file" ToolTipService.ToolTip="Open file">
                        <FontIcon Glyph="&#xE8E5;"/>
                    </Button>
                    <Button Name="saveFileButton" AutomationProperties.Name="Save file" ToolTipService.ToolTip="Save file" RelativePanel.RightOf="openFileButton">
                        <FontIcon Glyph="&#xE74E;"/>
                    </Button>
                    <Button Name="boldButton" AutomationProperties.Name="Bold" ToolTipService.ToolTip="Bold" RelativePanel.LeftOf="italicButton">
                        <FontIcon Glyph="&#xE8DD;"/>
                    </Button>
                    <Button Name="italicButton" AutomationProperties.Name="Italic" ToolTipService.ToolTip="Italic" RelativePanel.LeftOf="fontColorButton">
                        <FontIcon Glyph="&#xE8DB;"/>
                    </Button>
                    <DropDownButton Name="fontColorButton" AutomationProperties.Name="Font color" Background="Transparent" BorderThickness="0"
                                    RelativePanel.AlignRightWithPanel="True" ToolTipService.ToolTip="Font color">
                        <SymbolIcon Symbol="FontColor"/>
                        <DropDownButton.Flyout>
                            <Flyout Placement="Bottom">
                                <VariableSizedWrapGrid Name="SwatchGrid" MaximumRowsOrColumns="3" Orientation="Horizontal">
                                    <VariableSizedWrapGrid.Resources>
                                        <Style TargetType="Rectangle">
                                            <Setter Property="Width" Value="32"/>
                                            <Setter Property="Height" Value="32"/>
                                        </Style>
                                        <Style TargetType="Button">
                                            <Setter Property="Padding" Value="0"/>
                                            <Setter Property="MinWidth" Value="0"/>
                                            <Setter Property="MinHeight" Value="0"/>
                                            <Setter Property="Margin" Value="6"/>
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
                                </VariableSizedWrapGrid>
                            </Flyout>
                        </DropDownButton.Flyout>
                    </DropDownButton>
                    <RichEditBox Name="editor" Height="200" MinWidth="300" AutomationProperties.Name="Custom editor"
                                 RelativePanel.AlignLeftWithPanel="True" RelativePanel.AlignRightWithPanel="True" RelativePanel.Below="openFileButton"/>
                    <StackPanel Margin="0,10,0,0" Orientation="Horizontal" RelativePanel.AlignLeftWith="editor" RelativePanel.Below="editor">
                        <TextBlock Name="findBoxLabel" Margin="0,0,0,4" VerticalAlignment="Center" Text="Find:"/>
                        <TextBox Name="findBox" Width="224" Margin="10,0,0,0" PlaceholderText="Enter search text"/>
                    </StackPanel>
                </RelativePanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! RelativePanel
                let editor = try root.findName("editor") as! RichEditBox
                var currentColor = Colors.green

                let openFileButton = try root.findName("openFileButton") as! Button
                openFileButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    // Create the picker with the AppWindowId from the element
                    let picker = WinAppSDK.FileOpenPicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    picker.suggestedStartLocation = .documentsLibrary
                    picker.fileTypeFilter.append(".rtf")
                    Task {
                        // Show picker
                        guard let result = try? await picker.pickSingleFileAsync().get(),
                              // Open with StorageFile (needed for RichEditBox)
                              let file = try? await StorageFile.getFileFromPathAsync(result.path).get(),
                              let stream = try? await file.openAsync(.read).get() else { return }
                        // Load file into the RichEditBox
                        try? editor.document.loadFromStream(.formatRtf, stream)
                        try? stream.close()
                    }
                }
                let saveFileButton = try root.findName("saveFileButton") as! Button
                saveFileButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    // Create the picker with AppWindowId
                    let picker = WinAppSDK.FileSavePicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    picker.suggestedStartLocation = .documentsLibrary
                    picker.suggestedFileName = "New Document"
                    // Dropdown of file types the user can save the file as
                    _ = picker.fileTypeChoices.insert("Rich Text", [".rtf"].toVector())
                    Task {
                        // Show picker
                        guard let result = try? await picker.pickSaveFileAsync().get(),
                              // The pick result is a path only: no file exists after the pick, packaged or not, so it is created here
                              let folder = try? await StorageFolder.getFolderFromPathAsync(result.path.deletingLastPathComponent).get(),
                              let file = try? await folder.createFileAsync(result.path.lastPathComponent, .replaceExisting).get() else { return }
                        // Prevent updates to the remote version of the file until complete
                        try? CachedFileManager.deferUpdates(file)
                        // Write content into the file
                        guard let stream = try? await file.openAsync(.readWrite).get() else { return }
                        try? editor.document.saveToStream(.formatRtf, stream)
                        try? stream.close()
                        // Finalize file updates
                        let status = try? await CachedFileManager.completeUpdatesAsync(file).get()
                        // Unpackaged, CompleteUpdates fails although the file is written; only a status that was obtained counts
                        if let status, status != .complete {
                            let errorBox = MessageDialog("File \\(file.name) couldn't be saved.")
                            // A desktop app has no CoreWindow: the dialog needs its owner window before it can be shown
                            try? errorBox.thisPtr.initializeWithWindow(button.xamlRoot!.contentIslandEnvironment!.appWindowId.value)
                            _ = try? await errorBox.showAsync().get()
                        }
                    }
                }
                let boldButton = try root.findName("boldButton") as! Button
                boldButton.click.addHandler { _, _ in
                    editor.document.selection.characterFormat.bold = .toggle
                }
                let italicButton = try root.findName("italicButton") as! Button
                italicButton.click.addHandler { _, _ in
                    editor.document.selection.characterFormat.italic = .toggle
                }
                let swatches = try root.findName("SwatchGrid") as! VariableSizedWrapGrid
                for case let swatch as Button in swatches.children {
                    swatch.click.addHandler { sender, _ in
                        let button = sender as! Button
                        // Extract the color of the button that was clicked.
                        let color = ((button.content as! Rectangle).fill as! SolidColorBrush).color
                        editor.document.selection.characterFormat.foregroundColor = color
                        // The drop-down button is looked up from the editor's parent: capturing it would close a cycle (its flyout holds
                        // the swatches), and from inside the flyout its name is out of scope
                        let fontColorButton = try? (editor.parent as? FrameworkElement)?.findName("fontColorButton") as? DropDownButton
                        try? fontColorButton?.flyout?.hide()
                        _ = try? editor.focus(.keyboard)
                        currentColor = color
                    }
                }

                let findBox = try root.findName("findBox") as! TextBox
                let removeHighlights = {
                    guard let background = editor.background as? SolidColorBrush,
                          let foreground = editor.foreground as? SolidColorBrush else { return }
                    let documentRange = try? editor.document.getRange(0, WinAppSDK.TextConstants.maxUnitCount)
                    documentRange?.characterFormat.backgroundColor = background.color
                    documentRange?.characterFormat.foregroundColor = foreground.color
                }
                let highlightMatches = {
                    removeHighlights()
                    // Both are Color resources, so they come back boxed
                    guard let highlightBackground = boxedColor(Application.current.resources.lookup("SystemColorHighlightColor")),
                          let highlightForeground = boxedColor(Application.current.resources.lookup("SystemColorHighlightTextColor")),
                          !findBox.text.isEmpty, let searchRange = try? editor.document.getRange(0, 0) else { return }
                    while ((try? searchRange.findText(findBox.text, WinAppSDK.TextConstants.maxUnitCount, .none)) ?? 0) > 0 {
                        searchRange.characterFormat.backgroundColor = highlightBackground
                        searchRange.characterFormat.foregroundColor = highlightForeground
                    }
                }
                findBox.gotFocus.addHandler { _, _ in highlightMatches() }
                findBox.lostFocus.addHandler { _, _ in removeHighlights() }
                findBox.textChanged.addHandler { _, _ in highlightMatches() }

                editor.gotFocus.addHandler { sender, _ in
                    let editor = sender as! RichEditBox
                    var text = ""
                    try? editor.document.getText(.useCrlf, &text)
                    // reset colors to correct defaults for Focused state
                    if let background = Application.current.resources.lookup("TextControlBackgroundFocused") as? SolidColorBrush {
                        try? editor.document.getRange(0, WinAppSDK.TextConstants.maxUnitCount)?.characterFormat.backgroundColor = background.color
                    }
                }
                editor.textChanged.addHandler { sender, _ in
                    let editor = sender as! RichEditBox
                    if editor.document.selection.characterFormat.foregroundColor != currentColor {
                        editor.document.selection.characterFormat.foregroundColor = currentColor
                    }
                }
                """,
            stretches: true,
            wire: { root in
                let editor = try root.findName("editor") as! RichEditBox
                var currentColor = Colors.green

                let openFileButton = try root.findName("openFileButton") as! Button
                openFileButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    let picker = WinAppSDK.FileOpenPicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    picker.suggestedStartLocation = .documentsLibrary
                    picker.fileTypeFilter.append(".rtf")
                    Task {
                        guard let result = try? await picker.pickSingleFileAsync().get(),
                            let file = try? await StorageFile.getFileFromPathAsync(result.path).get(),
                            let stream = try? await file.openAsync(.read).get()
                        else { return }
                        try? editor.document.loadFromStream(.formatRtf, stream)
                        try? stream.close()
                    }
                }
                let saveFileButton = try root.findName("saveFileButton") as! Button
                saveFileButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    let picker = WinAppSDK.FileSavePicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    picker.suggestedStartLocation = .documentsLibrary
                    picker.suggestedFileName = "New Document"
                    _ = picker.fileTypeChoices.insert("Rich Text", [".rtf"].toVector())
                    Task {
                        // Show picker
                        guard let result = try? await picker.pickSaveFileAsync().get(),
                            // The pick result is a path only: no file exists after the pick, packaged or not, so it is created here
                            let folder = try? await StorageFolder.getFolderFromPathAsync(result.path.deletingLastPathComponent).get(),
                            let file = try? await folder.createFileAsync(result.path.lastPathComponent, .replaceExisting).get()
                        else { return }
                        // Prevent updates to the remote version of the file until complete
                        try? CachedFileManager.deferUpdates(file)
                        // Write content into the file
                        guard let stream = try? await file.openAsync(.readWrite).get() else { return }
                        try? editor.document.saveToStream(.formatRtf, stream)
                        try? stream.close()
                        // Finalize file updates
                        let status = try? await CachedFileManager.completeUpdatesAsync(file).get()
                        // Unpackaged, CompleteUpdates fails although the file is written; only a status that was obtained counts
                        if let status, status != .complete {
                            let errorBox = MessageDialog("File \(file.name) couldn't be saved.")
                            // A desktop app has no CoreWindow: the dialog needs its owner window before it can be shown
                            try? errorBox.thisPtr.initializeWithWindow(button.xamlRoot!.contentIslandEnvironment!.appWindowId.value)
                            _ = try? await errorBox.showAsync().get()
                        }
                    }
                }
                let boldButton = try root.findName("boldButton") as! Button
                boldButton.click.addHandler { _, _ in
                    editor.document.selection.characterFormat.bold = .toggle
                }
                let italicButton = try root.findName("italicButton") as! Button
                italicButton.click.addHandler { _, _ in
                    editor.document.selection.characterFormat.italic = .toggle
                }
                let swatches = try root.findName("SwatchGrid") as! VariableSizedWrapGrid
                for case let swatch as Button in swatches.children {
                    swatch.click.addHandler { sender, _ in
                        let button = sender as! Button
                        let color = ((button.content as! Rectangle).fill as! SolidColorBrush).color
                        editor.document.selection.characterFormat.foregroundColor = color
                        // The drop-down button is looked up from the editor's parent: capturing it would close a cycle (its flyout holds
                        // the swatches), and from inside the flyout its name is out of scope
                        let fontColorButton = try? (editor.parent as? FrameworkElement)?.findName("fontColorButton") as? DropDownButton
                        try? fontColorButton?.flyout?.hide()
                        _ = try? editor.focus(.keyboard)
                        currentColor = color
                    }
                }

                let findBox = try root.findName("findBox") as! TextBox
                let removeHighlights = {
                    guard let background = editor.background as? SolidColorBrush,
                        let foreground = editor.foreground as? SolidColorBrush
                    else { return }
                    let documentRange = try? editor.document.getRange(0, WinAppSDK.TextConstants.maxUnitCount)
                    documentRange?.characterFormat.backgroundColor = background.color
                    documentRange?.characterFormat.foregroundColor = foreground.color
                }
                let highlightMatches = {
                    removeHighlights()
                    // Both are Color resources, so they come back boxed
                    guard let highlightBackground = boxedColor(Application.current.resources.lookup("SystemColorHighlightColor")),
                        let highlightForeground = boxedColor(Application.current.resources.lookup("SystemColorHighlightTextColor")),
                        !findBox.text.isEmpty, let searchRange = try? editor.document.getRange(0, 0)
                    else { return }
                    while ((try? searchRange.findText(findBox.text, WinAppSDK.TextConstants.maxUnitCount, .none)) ?? 0) > 0 {
                        searchRange.characterFormat.backgroundColor = highlightBackground
                        searchRange.characterFormat.foregroundColor = highlightForeground
                    }
                }
                findBox.gotFocus.addHandler { _, _ in highlightMatches() }
                findBox.lostFocus.addHandler { _, _ in removeHighlights() }
                findBox.textChanged.addHandler { _, _ in highlightMatches() }

                editor.gotFocus.addHandler { sender, _ in
                    let editor = sender as! RichEditBox
                    var text = ""
                    try? editor.document.getText(.useCrlf, &text)
                    if let background = Application.current.resources.lookup("TextControlBackgroundFocused") as? SolidColorBrush {
                        try? editor.document.getRange(0, WinAppSDK.TextConstants.maxUnitCount)?.characterFormat.backgroundColor = background.color
                    }
                }
                editor.textChanged.addHandler { sender, _ in
                    let editor = sender as! RichEditBox
                    if editor.document.selection.characterFormat.foregroundColor != currentColor {
                        editor.document.selection.characterFormat.foregroundColor = currentColor
                    }
                }
            })
    }

    private static func mathMode() -> ControlExample {
        ControlExample(
            header: tr("Rich edit box in math mode"),
            xaml: #"""
                <StackPanel Spacing="8">
                    <RichTextBlock>
                        <Paragraph Margin="0,0,0,4">Math mode enables users to have input automatically recognized and converted to math expressions while being received.</Paragraph>
                        <Paragraph Margin="0,0,0,4">It uses <Hyperlink NavigateUri="https://www.unicode.org/notes/tn28/">Unicode Nearly Plain-Text Encoding of Mathematics</Hyperlink>, which allows mathematical notation to be represented in a linear format and automatically converted into proper math equations.</Paragraph>
                        <Paragraph Margin="0,0,0,4">For example, "4^2" is converted to "4&#x00b2;", and "\pi" is converted to "&#x03c0;".</Paragraph>
                        <Paragraph>Enabling math mode in a RichEditBox automatically switches the input font to Cambria Math. Additionally, toggling math mode clears any existing content and undo stack.</Paragraph>
                    </RichTextBlock>
                    <RichEditBox Name="MathEditor" Height="80" Width="724" FontSize="16" HorizontalAlignment="Left"/>
                </StackPanel>
                """#,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let mathEditor = try root.findName("MathEditor") as! RichEditBox

                try? mathEditor.document.setMathMode(.mathOnly)
                """,
            wire: { root in
                let mathEditor = try root.findName("MathEditor") as! RichEditBox

                try? mathEditor.document.setMathMode(.mathOnly)
            })
    }

    private static func mathML() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: mathMLOptionsXAML)
        return ControlExample(
            header: tr("Working with MathML in RichEditBox"),
            xaml: """
                <StackPanel Spacing="16">
                    <RichTextBlock>
                        <Paragraph Margin="0,0,0,4">The <Run FontWeight="SemiBold">SetMathML</Run> method takes a <Hyperlink NavigateUri="https://www.w3.org/Math/">MathML</Hyperlink> string and displays the equation in the <Run FontWeight="SemiBold">RichEditBox</Run> . It replaces any existing equation with the new one.</Paragraph>
                        <Paragraph Margin="0,0,0,4">The <Run FontWeight="SemiBold">GetMathML</Run> method retrieves the MathML string of the equation from the <Run FontWeight="SemiBold">RichEditBox</Run> . However, it only works if the equation is in a single line. If the text spans multiple lines, it returns an empty string, but the equation will still be rendered correctly.</Paragraph>
                        <Paragraph Margin="0,0,0,4">Setting the math mode in the <Run FontWeight="SemiBold">RichEditBox</Run> is necessary to use these methods. it can be enabled using <Run FontFamily="Consolas">SetMathMode(RichEditMathMode.MathOnly)</Run> .</Paragraph>
                        <Paragraph><Run FontWeight="SemiBold">SetMathML</Run> and <Run FontWeight="SemiBold">GetMathML</Run> can be used to restore and save equations.</Paragraph>
                    </RichTextBlock>
                    <RichEditBox Name="mathEditor2" FontSize="16" Height="80" Width="724" HorizontalAlignment="Left"/>
                    <TextBlock FontWeight="SemiBold" Text="MathML Code" Margin="0,0,0,-8"/>
                    <ScrollViewer MaxHeight="450" HorizontalScrollMode="Disabled" VerticalScrollMode="Auto"
                                  Background="{ThemeResource CardBackgroundFillColorDefaultBrush}" CornerRadius="4" HorizontalAlignment="Stretch"
                                  Padding="0,8,8,0">
                        <TextBlock Name="MathmlCode" FontFamily="Consolas, Cascadia Code" TextWrapping="Wrap" IsTextSelectionEnabled="True"/>
                    </ScrollViewer>
                </StackPanel>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! StackPanel
                let mathEditor2 = try root.findName("mathEditor2") as! RichEditBox
                let mathmlCode = try root.findName("MathmlCode") as! TextBlock

                try? mathEditor2.document.setMathMode(.mathOnly)
                mathmlCode.text = "<!-- No MathML content -->"

                mathEditor2.textChanged.addHandler { sender, _ in
                    // If MathML content is available, format and display it in the MathML presenter
                    var extractedMathML = ""
                    let mathEditor2 = sender as! RichEditBox
                    try? mathEditor2.document.getMathML(&extractedMathML)
                    mathmlCode.text = extractedMathML.isEmpty ? "<!-- No MathML content -->" : formatMathML(extractedMathML)
                }

                // Options: Button "Set sample formula"
                let setFormula = try options.requireElement("SetMathmlFormulaBtn") as! Button
                setFormula.click.addHandler { _, _ in
                    // The formula is written in black; on a dark theme it is set in white
                    let mathML = formulaMathML.replacingOccurrences(of: "#000000", with: mathEditor2.actualTheme == .dark ? "#FFFFFF" : "#000000")
                    try? mathEditor2.document.setMathML(mathML)
                }
                """#,
            options: options,
            stretches: true,
            wire: { root in
                let mathEditor2 = try root.findName("mathEditor2") as! RichEditBox
                let mathmlCode = try root.findName("MathmlCode") as! TextBlock

                try? mathEditor2.document.setMathMode(.mathOnly)
                mathmlCode.text = "<!-- No MathML content -->"

                mathEditor2.textChanged.addHandler { sender, _ in
                    var extractedMathML = ""
                    let mathEditor2 = sender as! RichEditBox
                    try? mathEditor2.document.getMathML(&extractedMathML)
                    mathmlCode.text = extractedMathML.isEmpty ? "<!-- No MathML content -->" : formatMathML(extractedMathML)
                }

                let setFormula: Button = options.requireElement("SetMathmlFormulaBtn")
                setFormula.click.addHandler { _, _ in
                    let mathML = formulaMathML.replacingOccurrences(of: "#000000", with: mathEditor2.actualTheme == .dark ? "#FFFFFF" : "#000000")
                    try? mathEditor2.document.setMathML(mathML)
                }
            })
    }

    /// 上游的示例公式。
    private static let formulaMathML = """
        <mml:math xmlns:mml="http://www.w3.org/1998/Math/MathML" display="block">
          <mml:mi mathcolor="#000000">x</mml:mi>
          <mml:mo mathcolor="#000000">\u{2208}</mml:mo>
          <mml:mi mathcolor="#000000">P</mml:mi>
          <mml:mfenced>
            <mml:mrow>
              <mml:mi mathcolor="#000000">A</mml:mi>
            </mml:mrow>
          </mml:mfenced>
          <mml:mo mathcolor="#000000">\u{2194}</mml:mo>
          <mml:mi mathcolor="#000000">x</mml:mi>
          <mml:mo mathcolor="#000000">\u{2286}</mml:mo>
          <mml:mi mathcolor="#000000">A</mml:mi>
        </mml:math>
        """

    /// 按标签逐层缩进 MathML。上游用 XDocument.Parse(...).ToString()，Windows 上的 Foundation 没有 XML 序列化器。
    private static func formatMathML(_ mathML: String) -> String {
        var depth = 0
        var lines: [String] = []
        var rest = Substring(mathML)
        while let start = rest.firstIndex(of: "<") {
            guard let end = rest[start...].firstIndex(of: ">") else { break }
            let text = rest[..<start].trimmingCharacters(in: .whitespacesAndNewlines)
            if !text.isEmpty {
                lines.append(String(repeating: "  ", count: depth) + text)
            }
            let tag = String(rest[start...end])
            if tag.hasPrefix("</") {
                depth -= 1
            }
            lines.append(String(repeating: "  ", count: max(depth, 0)) + tag)
            if !tag.hasPrefix("</") && !tag.hasPrefix("<!") && !tag.hasSuffix("/>") {
                depth += 1
            }
            rest = rest[rest.index(after: end)...]
        }
        return lines.joined(separator: "\n")
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let mathMLOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <Button Name="SetMathmlFormulaBtn" Content="Set sample formula" Style="{StaticResource AccentButtonStyle}"/>
        </StackPanel>
        """
}
