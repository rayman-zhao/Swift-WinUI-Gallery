import ControlsModule
import RsUI
import UWP
import WinAppSDK
import WinUI

/// RichTextBlock 的示例，对应上游 Samples/RichTextBlock/RichTextBlockPage.xaml。
enum RichTextBlockSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            simple(),
            selectionHighlight(),
            overflow(),
            textHighlighting(),
        ]
    }

    private static func simple() -> ControlExample {
        ControlExample(
            header: tr("A simple RichTextBlock."),
            xaml: """
                <RichTextBlock>
                    <Paragraph>I am a RichTextBlock.</Paragraph>
                </RichTextBlock>
                """)
    }

    private static func selectionHighlight() -> ControlExample {
        ControlExample(
            header: tr("A RichTextBlock with a custom selection highlight color."),
            xaml: """
                <RichTextBlock SelectionHighlightColor="Green">
                    <Paragraph>
                        RichTextBlock provides a rich text display container that supports<Run FontStyle="Italic" FontWeight="Bold">formatted text</Run>,
                        <Hyperlink NavigateUri="https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.documents.Hyperlink">hyperlinks</Hyperlink>,
                        inline images, and other rich content.
                    </Paragraph>
                    <Paragraph>RichTextBlock also supports a built-in overflow model.</Paragraph>
                </RichTextBlock>
                """)
    }

    /// 上游用 x:Bind 把 OverflowContentTarget 指向后两个容器；XamlReader 里没有绑定，这里在代码里接。
    private static func overflow() -> ControlExample {
        ControlExample(
            header: tr("A RichTextBlock with overflow."),
            xaml: """
                <Grid Height="300" ColumnDefinitions="*,*,*">
                    <RichTextBlock Name="RichTextBlock" Grid.Column="0" Margin="12,0" TextAlignment="Justify">
                        <Paragraph>
                            Linked text containers allow text which does not fit in one element to overflow into a different element on the page.
                            Creative use of linked text containers enables basic multicolumn support and other advanced page layouts.
                        </Paragraph>
                        <Paragraph>
                            Duis sed nulla metus, id hendrerit velit. Curabitur dolor purus, bibendum eu cursus lacinia, interdum vel augue.
                            Aenean euismod eros et sapien vehicula dictum. Duis ullamcorper, turpis nec feugiat tincidunt, dui erat luctus risus,
                            aliquam accumsan lacus est vel quam. Nunc lacus massa, varius eget accumsan id, congue sed orci. Duis dignissim
                            hendrerit egestas. Proin ut turpis magna, sit amet porta erat. Nunc semper metus nec magna imperdiet nec vestibulum
                            dui fringilla. Sed sed ante libero, nec porttitor mi. Ut luctus, neque vitae placerat egestas, urna leo auctor magna,
                            sit amet ultricies ipsum felis quis sapien. Proin eleifend varius dui, at vestibulum nunc consectetur nec.
                            Mauris nulla elit, ultrices a sodales non, aliquam ac est. Quisque sit amet risus nulla. Quisque vestibulum posuere
                            velit, vitae vestibulum eros scelerisque sit amet. In in risus est, at laoreet dolor. Nullam aliquet pellentesque
                            convallis. Ut vel tincidunt nulla. Mauris auctor tincidunt auctor. Aenean orci ante, vulputate ac sagittis sit amet,
                            consequat at mi. Morbi elementum purus consectetur nisi adipiscing vitae blandit sapien placerat. Aliquam adipiscing
                            tortor non sem lobortis consectetur mattis felis rhoncus. Nunc eu nunc rhoncus arcu sollicitudin ultrices.
                            In vulputate eros in mauris aliquam id dignissim nisl laoreet.
                        </Paragraph>
                    </RichTextBlock>
                    <RichTextBlockOverflow Name="firstOverflowContainer" Grid.Column="1" Margin="12,0" AutomationProperties.Name="firstOverflowContainer"/>
                    <RichTextBlockOverflow Name="secondOverflowContainer" Grid.Column="2" Margin="12,0" AutomationProperties.Name="secondOverflowContainer"/>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let richTextBlock = try root.findName("RichTextBlock") as! RichTextBlock
                let firstOverflowContainer = try root.findName("firstOverflowContainer") as! RichTextBlockOverflow
                let secondOverflowContainer = try root.findName("secondOverflowContainer") as! RichTextBlockOverflow

                richTextBlock.overflowContentTarget = firstOverflowContainer
                firstOverflowContainer.overflowContentTarget = secondOverflowContainer
                """,
            stretches: true,
            wire: { root in
                let richTextBlock = try root.findName("RichTextBlock") as! RichTextBlock
                let firstOverflowContainer = try root.findName("firstOverflowContainer") as! RichTextBlockOverflow
                let secondOverflowContainer = try root.findName("secondOverflowContainer") as! RichTextBlockOverflow

                richTextBlock.overflowContentTarget = firstOverflowContainer
                firstOverflowContainer.overflowContentTarget = secondOverflowContainer
            })
    }

    /// 上游的 ComboBox 初始选中 Yellow，选择变化时套用高亮；这里的处理器接得晚，初始高亮在 wire 里先套一次。
    private static func textHighlighting() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: highlightingOptionsXAML)
        return ControlExample(
            header: tr("RichTextBlock with custom TextHighlighting"),
            xaml: """
                <RichTextBlock Name="TextHighlightingRichTextBlock">
                    <Paragraph>
                        Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua
                    </Paragraph>
                </RichTextBlock>
                """,
            swift: """
                let richTextBlock = try XamlReader.load(xaml) as! RichTextBlock

                // Get text range and highlighter
                let highlight = { (color: UWP.Color) in
                    let highlighter = TextHighlighter()
                    highlighter.background = SolidColorBrush(color)
                    highlighter.ranges.append(TextRange(startIndex: 28, length: 11))
                    // Switch texthighlighter
                    richTextBlock.textHighlighters.clear()
                    richTextBlock.textHighlighters.append(highlighter)
                }

                // Options: ComboBox "Text highlighting color" (Yellow, Red, Blue), it starts on Yellow
                let highlightColorComboBox: ComboBox = options.requireElement("HighlightColorComboBox")
                highlightColorComboBox.selectionChanged.addHandler { sender, _ in
                    // Get color to use
                    let color: UWP.Color
                    switch (sender as? ComboBox)?.selectedIndex {
                    case 1: color = Colors.red
                    case 2: color = Colors.blue
                    default: color = Colors.yellow
                    }
                    highlight(color)
                }
                highlight(Colors.yellow)
                """,
            options: options,
            wire: { root in
                let richTextBlock = root as! RichTextBlock

                // Get text range and highlighter
                let highlight = { (color: UWP.Color) in
                    let highlighter = TextHighlighter()
                    highlighter.background = SolidColorBrush(color)
                    highlighter.ranges.append(TextRange(startIndex: 28, length: 11))
                    richTextBlock.textHighlighters.clear()
                    richTextBlock.textHighlighters.append(highlighter)
                }

                let highlightColorComboBox: ComboBox = options.requireElement("HighlightColorComboBox")
                highlightColorComboBox.selectionChanged.addHandler { sender, _ in
                    let color: UWP.Color
                    switch (sender as? ComboBox)?.selectedIndex {
                    case 1: color = Colors.red
                    case 2: color = Colors.blue
                    default: color = Colors.yellow
                    }
                    highlight(color)
                }
                highlight(Colors.yellow)
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let highlightingOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <ComboBox Name="HighlightColorComboBox" Header="Text highlighting color" SelectedIndex="0">
                <ComboBoxItem Content="Yellow"/>
                <ComboBoxItem Content="Red"/>
                <ComboBoxItem Content="Blue"/>
            </ComboBox>
        </StackPanel>
        """
}
