import ControlsModule
import Foundation
import RsUI
import UWP
import WinAppSDK
import WinUI

/// 草稿板的状态和操作，对应上游 ScratchPadPage 的代码后置：加载、重置、回车缩进、Tab 缩进与取消缩进、
/// 输入 > 和 = 时自动补全、着色。WinRT 事件表强持这里的处理器，处理器强持本对象；本对象只持有编辑框的文档
/// 和几个同级元素，不持有编辑框本身，不成环。
private final class ScratchPad {
    private let document: WinAppSDK.RichEditTextDocument
    private let scratchPad: ScrollViewer
    private let loadStatus: TextBlock
    private var oldText = ScratchPad.defaultScratchXAML
    private var lastChangeFromTyping = false

    init(editor: RichEditBox, scratchPad: ScrollViewer, loadStatus: TextBlock, loadButton: Button, resetButton: Button) {
        document = editor.document!
        self.scratchPad = scratchPad
        self.loadStatus = loadStatus

        try? document.setText(.none, oldText)
        applyColors(editor)
        showPlaceholder()

        editor.textChanged.addHandler { [self] _, _ in textChanged() }
        editor.keyDown.addHandler { [self] _, args in tabKeyDown(args) }
        editor.previewKeyUp.addHandler { [self] sender, args in
            guard let args else { return }
            lastChangeFromTyping = true
            switch args.key {
            case .f5:
                loadContent()
                lastChangeFromTyping = false
                applyColors(sender)
            case .enter:
                handleEnter()
            default:
                break
            }
        }
        editor.actualThemeChanged.addHandler { [self] sender, _ in applyColors(sender) }
        loadButton.click.addHandler { [self] sender, _ in
            loadContent()
            lastChangeFromTyping = false
            applyColors(sender)
        }
        resetButton.click.addHandler { [self] sender, _ in
            reset(sender as? Button, theme: (sender as? FrameworkElement)?.actualTheme ?? .default)
        }
    }

    private var text: String {
        var value = ""
        try? document.getText(.none, &value)
        return value
    }

    private func showPlaceholder() {
        let message = TextBlock()
        message.text = "Click the Load button to load the content below."
        message.horizontalAlignment = .center
        message.verticalAlignment = .center
        message.textWrapping = .wrap
        scratchPad.content = message
    }

    private func loadContent() {
        loadStatus.text = ""  // Clear the log before loading
        do {
            scratchPad.content = try XamlReader.load(Self.addXMLNamespace(text)) as? UIElement
            loadStatus.text = "Load successful."
        } catch {
            loadStatus.text = "\(error)\n\(loadStatus.text)"
        }
        loadStatus.opacity = 1
    }

    private func applyColors(_ sender: Any?) {
        XamlTextFormatter.applyColors(to: document, lightTheme: (sender as? FrameworkElement)?.actualTheme != .dark)
    }

    private func reset(_ button: Button?, theme: ElementTheme) {
        let dialog = ContentDialog()
        dialog.xamlRoot = button?.xamlRoot
        dialog.title = "Are you sure you want to reset?"
        dialog.content = "Resetting to the default content will replace your current content. Are you sure you want to reset?"
        dialog.primaryButtonText = "Reset"
        dialog.closeButtonText = "Cancel"
        dialog.defaultButton = .primary
        dialog.requestedTheme = theme

        Task {
            let answer = try? await dialog.showAsync().get()
            guard answer == .primary else { return }
            oldText = Self.defaultScratchXAML
            try? document.setText(.none, oldText)
            applyColors(button)
            showPlaceholder()
            loadStatus.text = ""
        }
    }

    private func insert(_ string: String, cursorAfter: Bool) {
        let selectionStart = document.selection.startPosition
        lastChangeFromTyping = false
        (try? document.getRange(selectionStart, selectionStart))?.text = string
        document.selection.startPosition = selectionStart + (cursorAfter ? Int32(string.count) : 0)
    }

    private func textChanged() {
        if document.selection.length == 0 && lastChangeFromTyping {
            if loadStatus.text == "Load successful." {
                loadStatus.text = ""
            } else {
                loadStatus.opacity = 0.5  // dim the message which is now old
            }

            let characters = Array(text)
            if characters.count == oldText.count + 1 {
                // Added just one character
                let selectionIndex = Int(document.selection.startPosition)
                guard selectionIndex >= 2, selectionIndex <= characters.count else { return updateOldText() }
                if characters[selectionIndex - 1] == ">", characters[selectionIndex - 2] != "/" {
                    // If we found a start tag and there wasn't already a close of that tag
                    let tagStartIndex = lastIndex(of: "<", atOrBefore: selectionIndex - 1, in: characters)
                    if tagStartIndex >= 0, lastIndex(of: ">", atOrBefore: selectionIndex - 2, in: characters) < tagStartIndex {
                        let rest = Array(characters[(tagStartIndex + 1)...])
                        let nameEndIndex = rest.firstIndex { $0 == " " || $0 == "/" || $0 == ">" || $0 == "\t" || $0 == "\r" || $0 == "\n" } ?? -1
                        if nameEndIndex > 0 {
                            let name = String(rest[..<nameEndIndex])
                            if name != "!--" {  // don't add a close tag for a comment
                                insert("</" + name + ">", cursorAfter: false)
                            }
                        }
                    }
                } else if selectionIndex >= 1, characters[selectionIndex - 1] == "=",
                    selectionIndex >= characters.count - 1 || characters[selectionIndex] != "\""
                {
                    // Might want to auto-insert quotes for a property: check that this is inside a tag, just after a property name.
                    let lastTagIndex = lastIndex(ofAny: ["<", ">"], atOrBefore: selectionIndex, in: characters)
                    if lastTagIndex >= 0, characters[lastTagIndex] == "<" {
                        let quoteIndex = lastIndex(of: "\"", atOrBefore: selectionIndex, in: characters)
                        if quoteIndex < lastTagIndex || (quoteIndex > 0 && characters[quoteIndex - 1] != "=") {
                            insert("\"\"", cursorAfter: false)
                            document.selection.startPosition += 1
                        }
                    }
                }
            }
        }
        updateOldText()
    }

    private func updateOldText() {
        oldText = text
    }

    private func handleEnter() {
        try? document.beginUndoGroup()
        let previousLine = textPreviousLine()
        let indent = String(previousLine.prefix(while: \.isWhitespace))
        insert(indent, cursorAfter: true)

        // If this looks like the start of content area in a tag, further indent and put the end tag on a new line.
        let selectionStart = document.selection.startPosition
        guard let range = try? document.getRange(selectionStart, selectionStart + 2), range.text == "</" else {
            try? document.endUndoGroup()
            return
        }
        insert("    ", cursorAfter: true)
        let caret = document.selection.startPosition
        (try? document.getRange(caret, caret))?.text = "\n" + indent
        try? document.endUndoGroup()
    }

    private func textPreviousLine() -> String {
        let characters = Array(text)
        let selectionIndex = Int(document.selection.startPosition)
        guard selectionIndex > 0 else { return "" }
        let endOfLineIndex = lastIndex(ofAny: ["\r", "\n"], atOrBefore: selectionIndex - 1, in: characters)
        guard endOfLineIndex > 0 else { return "" }
        let startOfLineIndex = lastIndex(ofAny: ["\r", "\n"], atOrBefore: endOfLineIndex - 1, in: characters) + 1
        return String(characters[startOfLineIndex..<endOfLineIndex])
    }

    private func tabKeyDown(_ args: KeyRoutedEventArgs?) {
        guard let args else { return }
        lastChangeFromTyping = true
        guard args.key == .tab, document.selection.length > 1 else { return }

        let shiftState = (try? InputKeyboardSource.getKeyStateForCurrentThread(.shift))?.rawValue ?? 0
        let shiftDown = shiftState & CoreVirtualKeyStates.down.rawValue != 0

        let characters = Array(text)
        var selectionStart = Int(document.selection.startPosition)
        var selectionEnd = selectionStart + Int(document.selection.length)
        let lineStart = lastIndex(ofAny: ["\r", "\n"], atOrBefore: selectionStart, in: characters) + 1
        var range = try? document.getRange(Int32(lineStart), Int32(lineStart))

        if !shiftDown {  // Indent
            range?.text = "    "
            selectionStart += 4
            selectionEnd += 4
            _ = try? range?.move(.paragraph, 1)
            while let current = range, Int(current.startPosition) < selectionEnd {
                current.text = "    "
                selectionEnd += 4
                _ = try? current.move(.paragraph, 1)
            }
        } else {  // Unindent
            var firstLine = true
            while let current = range, Int(current.startPosition) < selectionEnd {
                _ = try? current.moveEnd(.character, 4)
                let whitespace = Int32(current.text.filter(\.isWhitespace).count)
                guard let leading = try? document.getRange(current.startPosition, current.startPosition + whitespace) else { break }
                leading.text = ""
                if firstLine {
                    firstLine = false
                    selectionStart -= Int(whitespace)
                }
                selectionEnd -= Int(whitespace)
                _ = try? leading.move(.paragraph, 1)
                range = leading
            }
        }

        document.selection.startPosition = Int32(selectionStart)
        document.selection.endPosition = Int32(selectionEnd)
        args.handled = true
    }

    // 上游的 AddXmlNamespace：根元素缺命名空间时补上默认命名空间和 x 前缀，插在根标签名之后。
    static func addXMLNamespace(_ markup: String) throws -> String {
        let markup = markup.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let end = markup.firstIndex(where: { $0 == " " || $0 == "/" || $0 == ">" }) else { throw MarkupError("No end tag.") }
        return markup[..<end]
            + " xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation' xmlns:x='http://schemas.microsoft.com/winfx/2006/xaml' "
            + markup[end...]
    }

    static let defaultScratchXAML = """
        <StackPanel  BorderThickness="1" BorderBrush="Green" CornerRadius="4" Padding="3">
            <!-- Note: {x:Bind} is not supported in Scratch Pad. -->
            <TextBlock>This is a sample TextBlock.</TextBlock>
            <Button Content="Click me!"/>

            <!-- Note: Syntax highlighting updates on 'Load'. -->
        </StackPanel>
        """
}

private struct MarkupError: Error, CustomStringConvertible {
    let description: String

    init(_ description: String) {
        self.description = description
    }
}

// C# 的 LastIndexOfAny(chars, startIndex)：从 startIndex 起（含）向前找，找不到返回 -1。
private func lastIndex(ofAny characters: [Character], atOrBefore index: Int, in text: [Character]) -> Int {
    guard index >= 0 else { return -1 }
    let upper = min(index, text.count - 1)
    guard upper >= 0 else { return -1 }
    return text[...upper].lastIndex { characters.contains($0) } ?? -1
}

private func lastIndex(of character: Character, atOrBefore index: Int, in text: [Character]) -> Int {
    lastIndex(ofAny: [character], atOrBefore: index, in: text)
}

/// 语法着色，对应上游的 XamlTextFormatter：把文本分成标签、标签名、属性名、属性值、注释、内容等区段，逐段设前景色。
private enum XamlTextFormatter {
    private enum ZoneType {
        case unknown, openTag, endTag, tagName, propertyName, propertyValue, whitespace, comment, content
    }

    static func applyColors(to document: WinAppSDK.RichEditTextDocument, lightTheme: Bool) {
        try? document.beginUndoGroup()

        var text = ""
        try? document.getText(.none, &text)
        let characters = Array(text)
        let updateZone = { (start: Int, end: Int, zoneType: ZoneType) in
            guard start < end, let range = try? document.getRange(Int32(start), Int32(end)) else { return }
            let color: UWP.Color
            switch zoneType {
            case .openTag, .endTag: color = lightTheme ? Colors.blue : Colors.gray
            case .tagName: color = lightTheme ? Colors.brown : Colors.white
            case .propertyName: color = lightTheme ? Colors.red : Colors.lightSkyBlue
            case .propertyValue: color = lightTheme ? Colors.blue : Colors.dodgerBlue
            case .comment: color = lightTheme ? Colors.green : Colors.limeGreen
            case .whitespace, .content, .unknown: color = lightTheme ? Colors.black : Colors.white
            }
            range.characterFormat.foregroundColor = color
        }
        let startsWith = { (prefix: String, index: Int) in
            characters.count - index >= prefix.count && String(characters[index..<(index + prefix.count)]) == prefix
        }
        let firstIndex = { (needle: Character, index: Int) -> Int? in
            guard index >= 0 else { return nil }
            return characters[index...].firstIndex(of: needle)
        }

        var startIndex = 0
        var currentZoneType = ZoneType.unknown
        var inATag = false
        var currentIndex = 0
        while currentIndex < characters.count {
            let character = characters[currentIndex]
            if character.isWhitespace {
                if currentZoneType != .whitespace {
                    updateZone(startIndex, currentIndex, currentZoneType)
                    startIndex = currentIndex
                    currentZoneType = .whitespace
                }
                // else already whitespace, so continue
            } else if character == "<" {
                updateZone(startIndex, currentIndex, currentZoneType)
                startIndex = currentIndex
                if startsWith("<!--", currentIndex) {
                    currentZoneType = .comment
                    currentIndex += 3
                    // Look for end of comment
                    if let end = firstIndex(">", currentIndex + 3) { currentIndex = end }
                } else {
                    currentZoneType = .openTag
                    inATag = true
                }
            } else if character == "/" {
                // This could either be "</" at the start a tag like "</StackPanel>", or "/>" at the end of a tag like "<Button/>".
                if currentZoneType != .openTag && currentZoneType != .endTag {
                    updateZone(startIndex, currentIndex, currentZoneType)
                    startIndex = currentIndex
                    currentZoneType = .endTag
                    inATag = false
                }
                // else already end tag, so continue
            } else if character == ">" {
                if currentZoneType != .endTag {
                    updateZone(startIndex, currentIndex, currentZoneType)
                    startIndex = currentIndex
                    currentZoneType = .endTag
                    inATag = false
                }
                // else already end tag, so continue
            } else {
                if currentZoneType == .openTag {
                    updateZone(startIndex, currentIndex, currentZoneType)
                    startIndex = currentIndex
                    currentZoneType = .tagName
                } else if currentZoneType == .propertyName && character == "=" {
                    updateZone(startIndex, currentIndex, currentZoneType)
                    startIndex = currentIndex
                    currentZoneType = .propertyValue

                    // Look for the end of the value
                    if currentIndex < characters.count - 2, characters[currentIndex + 1] == "\"",
                        let end = firstIndex("\"", currentIndex + 2)
                    {
                        currentIndex = end
                    }
                } else if currentZoneType != .tagName && currentZoneType != .propertyName
                    && currentZoneType != .propertyValue && inATag
                {
                    updateZone(startIndex, currentIndex, currentZoneType)
                    startIndex = currentIndex
                    currentZoneType = .propertyName
                } else if !inATag {
                    updateZone(startIndex, currentIndex, currentZoneType)
                    startIndex = currentIndex
                    currentZoneType = .content
                }
                // else already ...other..., so continue
            }
            currentIndex += 1
        }
        try? document.endUndoGroup()
    }
}

/// ScratchPad 的示例，对应上游 Samples/ScratchPad/ScratchPadPage.xaml。上游这一页没有 ControlExample：编辑器和加载区直接是页面根元素，
/// 这里整页放进一张没有标题的示例卡片，撑满页头以下的高度。上游没有源码显示，这里给出加载部分的 Swift。
enum ScratchPadSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: "",
                xaml: """
                    <Grid xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" RowDefinitions="*,*">
                        <ScrollViewer Name="scratchPad" Background="{ThemeResource SolidBackgroundFillColorBaseBrush}"
                                      HorizontalScrollBarVisibility="Visible" HorizontalScrollMode="Auto" VerticalScrollMode="Auto"/>

                        <Grid Grid.Row="1" Padding="12" Background="{ThemeResource ExpanderContentBackground}"
                              BorderBrush="{ThemeResource DividerStrokeColorDefaultBrush}" BorderThickness="0,1,0,0" ColumnSpacing="12" RowSpacing="8">
                            <Grid.RowDefinitions>
                                <RowDefinition Height="*"/>
                                <RowDefinition Height="Auto"/>
                            </Grid.RowDefinitions>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="Auto" MinWidth="168"/>
                            </Grid.ColumnDefinitions>

                            <RichEditBox Name="textbox" AcceptsReturn="True" AutomationProperties.Name="XAML markup textbox"
                                         FontFamily="Consolas" FontSize="12" IsSpellCheckEnabled="False"
                                         ScrollViewer.HorizontalScrollBarVisibility="Auto" ScrollViewer.VerticalScrollBarVisibility="Auto"/>
                            <StackPanel Grid.Column="1" HorizontalAlignment="Stretch" VerticalAlignment="Top" Spacing="8">
                                <Button Name="loadButton" HorizontalAlignment="Stretch" Content="Load" Style="{StaticResource AccentButtonStyle}"/>
                                <Button Name="resetButton" HorizontalAlignment="Stretch" Content="Reset"
                                        ToolTipService.ToolTip="Resets to the default scratch pad content"/>
                            </StackPanel>
                            <TextBlock Name="loadStatus" Grid.Row="1" Grid.ColumnSpan="2"/>
                        </Grid>
                    </Grid>
                    """,
                swift: ##"""
                    let root = try XamlReader.load(xaml) as! Grid
                    let scratchPad = try root.findName("scratchPad") as! ScrollViewer
                    let loadStatus = try root.findName("loadStatus") as! TextBlock
                    let document = (try root.findName("textbox") as! RichEditBox).document!

                    let defaultScratchXAML = #"""
                        <StackPanel  BorderThickness="1" BorderBrush="Green" CornerRadius="4" Padding="3">
                            <TextBlock>This is a sample TextBlock.</TextBlock>
                            <Button Content="Click me!"/>
                        </StackPanel>
                        """#
                    try document.setText(.none, defaultScratchXAML)

                    // Load (the Load button or F5). XamlReader needs the namespaces on the root element; there is no
                    // XAML compiler, so x:Bind and other compiled markup extensions are not supported.
                    func addXMLNamespace(_ markup: String) throws -> String {
                        let markup = markup.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard let end = markup.firstIndex(where: { $0 == " " || $0 == "/" || $0 == ">" }) else {
                            throw MarkupError("No end tag.")
                        }
                        return markup[..<end]
                            + " xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation' xmlns:x='http://schemas.microsoft.com/winfx/2006/xaml' "
                            + markup[end...]
                    }

                    func loadContent() {
                        loadStatus.text = ""
                        do {
                            var text = ""
                            try document.getText(.none, &text)
                            scratchPad.content = try XamlReader.load(try addXMLNamespace(text)) as? UIElement
                            loadStatus.text = "Load successful."
                        } catch {
                            loadStatus.text = "\(error)\n\(loadStatus.text)"
                        }
                        loadStatus.opacity = 1
                    }

                    // The editor also indents on Enter, indents and unindents a selection on Tab and Shift+Tab, inserts the
                    // closing tag after ">" and quotes after "=", and colors the markup after each load; see the sample source.
                    """##,
                fillsPage: true,
                wire: { root in
                    _ = ScratchPad(
                        editor: try root.findName("textbox") as! RichEditBox,
                        scratchPad: try root.findName("scratchPad") as! ScrollViewer,
                        loadStatus: try root.findName("loadStatus") as! TextBlock,
                        loadButton: try root.findName("loadButton") as! Button,
                        resetButton: try root.findName("resetButton") as! Button)
                })
        ]
    }
}
