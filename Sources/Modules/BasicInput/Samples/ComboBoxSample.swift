import ControlsModule
import CppWinRT
import RsUI
import UWP
import WinUI

/// ComboBox 的示例，对应上游 Samples/ComboBox/ComboBoxPage.xaml。上游靠 x:Bind 设 ItemsSource 和输出，这里在代码里接。
/// 输出文字上游套 OutputTextBlockStyle（正文样式加 8,8,0,0 的边距），这个样式是上游应用自己的，这里直接写边距。
/// ItemsSource 要的是 IInspectable 的向量，直接赋 Swift 数组会抛参数错误；single_threaded_vector_inspectable
/// 把字符串数组转成它（同 RsUI 设置页的下拉框）。取选中项一律用 selectedIndex，装箱的字符串取不回来。
enum ComboBoxSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            inline(),
            itemsSource(),
            editable(),
        ]
    }

    private static func inline() -> ControlExample {
        ControlExample(
            header: tr("A ComboBox with items defined inline and its width set."),
            xaml: """
                <StackPanel>
                    <ComboBox
                        Name="Colors"
                        Width="200"
                        Header="Colors"
                        PlaceholderText="Pick a color">
                        <ComboBoxItem Content="Blue"/>
                        <ComboBoxItem Content="Green"/>
                        <ComboBoxItem Content="Red"/>
                        <ComboBoxItem Content="Yellow"/>
                    </ComboBox>
                    <Rectangle Name="Output" Width="100" Height="30" Margin="0,8,0,0"/>
                </StackPanel>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! StackPanel
                let colorBox = try root.findName("Colors") as! ComboBox
                let output = try root.findName("Output") as! Rectangle
                let brushes = [
                    SolidColorBrush(Color(a: 0xFF, r: 0, g: 0, b: 0xFF)),  // Blue
                    SolidColorBrush(Color(a: 0xFF, r: 0, g: 128, b: 0)),  // Green
                    SolidColorBrush(Color(a: 0xFF, r: 0xFF, g: 0, b: 0)),  // Red
                    SolidColorBrush(Color(a: 0xFF, r: 0xFF, g: 0xFF, b: 0)),  // Yellow
                ]
                colorBox.selectionChanged.addHandler { _, _ in
                    if colorBox.selectedIndex >= 0 {
                        output.fill = brushes[Int(colorBox.selectedIndex)]
                    }
                }
                """#,
            wire: { root in
                let colorBox = try root.findName("Colors") as! ComboBox
                let output = try root.findName("Output") as! Rectangle
                let brushes: [Brush] = [
                    SolidColorBrush(Color(a: 0xFF, r: 0, g: 0, b: 0xFF)),
                    SolidColorBrush(Color(a: 0xFF, r: 0, g: 128, b: 0)),
                    SolidColorBrush(Color(a: 0xFF, r: 0xFF, g: 0, b: 0)),
                    SolidColorBrush(Color(a: 0xFF, r: 0xFF, g: 0xFF, b: 0)),
                ]
                colorBox.selectionChanged.addHandler { _, _ in
                    if colorBox.selectedIndex >= 0 {
                        output.fill = brushes[Int(colorBox.selectedIndex)]
                    }
                }
            })
    }

    private static func itemsSource() -> ControlExample {
        ControlExample(
            header: tr("A ComboBox with its ItemsSource set."),
            xaml: """
                <StackPanel>
                    <ComboBox
                        Name="Font"
                        MinWidth="200"
                        Header="Font"/>
                    <TextBlock Name="FontOutput" Margin="8,8,0,0" Text="You can set the font used for this text."/>
                </StackPanel>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! StackPanel
                let fontBox = try root.findName("Font") as! ComboBox
                let output = try root.findName("FontOutput") as! TextBlock
                let fonts = ["Arial", "Comic Sans MS", "Courier New", "Segoe UI", "Times New Roman"]
                fontBox.itemsSource = single_threaded_vector_inspectable(fonts)
                fontBox.selectedIndex = 2
                fontBox.selectionChanged.addHandler { _, _ in
                    output.fontFamily = FontFamily(fonts[Int(fontBox.selectedIndex)])
                }
                output.fontFamily = FontFamily(fonts[2])
                """#,
            wire: { root in
                let fontBox = try root.findName("Font") as! ComboBox
                let output = try root.findName("FontOutput") as! TextBlock
                let fonts = ["Arial", "Comic Sans MS", "Courier New", "Segoe UI", "Times New Roman"]
                fontBox.itemsSource = single_threaded_vector_inspectable(fonts)
                fontBox.selectedIndex = 2
                fontBox.selectionChanged.addHandler { _, _ in
                    output.fontFamily = FontFamily(fonts[Int(fontBox.selectedIndex)])
                }
                output.fontFamily = FontFamily(fonts[2])
            })
    }

    /// 上游在 TextSubmitted 里把 8 到 100 之外的输入退回去并弹对话框说明；对话框挂在下拉框所在的 XamlRoot 上。
    // TODO: 上游的字号列表是 double；single_threaded_vector_inspectable 只收字符串，这里用字符串。
    // FIXME: 上游对列表之外、8 到 100 之间的自定义值会把 SelectedItem 设成它；这里只套用字号，不改选中项。
    private static func editable() -> ControlExample {
        ControlExample(
            header: tr("An editable ComboBox."),
            xaml: """
                <StackPanel>
                    <ComboBox
                        Name="Sizes"
                        Width="200"
                        Header="Font Size"
                        IsEditable="True"/>
                    <TextBlock Name="SizeOutput" Margin="8,8,0,0" FontFamily="Segoe UI" Text="You can set the font size used for this text."/>
                </StackPanel>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! StackPanel
                let sizeBox = try root.findName("Sizes") as! ComboBox
                let output = try root.findName("SizeOutput") as! TextBlock
                let sizes = ["8", "9", "10", "11", "12", "14", "16", "18", "20", "24", "28", "36", "48", "72"]
                sizeBox.itemsSource = single_threaded_vector_inspectable(sizes)
                sizeBox.selectedIndex = 2
                sizeBox.selectionChanged.addHandler { _, _ in
                    output.fontSize = Double(sizes[Int(sizeBox.selectedIndex)])!
                }
                output.fontSize = 10

                sizeBox.textSubmitted.addHandler { _, args in
                    // Handled: the framework must not pick an item on its own.
                    args?.handled = true
                    // A number between 8 and 100 is accepted; anything else is rejected with a dialog.
                    guard let value = Double(sizeBox.text), value > 8, value < 100 else {
                        sizeBox.text = sizes[Int(sizeBox.selectedIndex)]
                        let dialog = ContentDialog()
                        dialog.content = "The font size must be a number between 8 and 100."
                        dialog.closeButtonText = "Close"
                        dialog.defaultButton = .close
                        dialog.xamlRoot = sizeBox.xamlRoot
                        Task {
                            _ = try? await dialog.showAsync().get()
                        }
                        return
                    }
                    output.fontSize = value
                }
                """#,
            wire: { root in
                let sizeBox = try root.findName("Sizes") as! ComboBox
                let output = try root.findName("SizeOutput") as! TextBlock
                let sizes = ["8", "9", "10", "11", "12", "14", "16", "18", "20", "24", "28", "36", "48", "72"]
                sizeBox.itemsSource = single_threaded_vector_inspectable(sizes)
                sizeBox.selectedIndex = 2
                sizeBox.selectionChanged.addHandler { _, _ in
                    output.fontSize = Double(sizes[Int(sizeBox.selectedIndex)])!
                }
                output.fontSize = 10
                sizeBox.textSubmitted.addHandler { _, args in
                    args?.handled = true
                    guard let value = Double(sizeBox.text), value > 8, value < 100 else {
                        sizeBox.text = sizes[Int(sizeBox.selectedIndex)]
                        let dialog = ContentDialog()
                        dialog.content = "The font size must be a number between 8 and 100."
                        dialog.closeButtonText = "Close"
                        dialog.defaultButton = .close
                        dialog.xamlRoot = sizeBox.xamlRoot
                        Task {
                            _ = try? await dialog.showAsync().get()
                        }
                        return
                    }
                    output.fontSize = value
                }
            })
    }
}
