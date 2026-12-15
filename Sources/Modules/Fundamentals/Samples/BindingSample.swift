import ControlsModule
import Foundation
import Observation
import RsUI
import UWP
import WinUI
import WindowsFoundation

/// Binding 的示例，对应上游 Samples/Binding/BindingPage.xaml。上游整页用 x:Bind，那是 XAML 编译器生成的代码；
/// 这里的标记由 XamlReader 在运行时加载，没有编译绑定，带属性路径的 {Binding} 也不能用。
/// 每个示例保持上游的界面和行为，同步改由 Swift 完成：控件之间用 TextChanged 等事件，视图模型用 Observation。
@MainActor
@Observable
final class ExampleViewModel {
    var title = ""
    var description = ""
    var nullString: String?
}

/// 示例 4 的转换器：上游的 EmptyStringToVisibilityConverter 实现 IValueConverter 给 {Binding, Converter=…} 用。
private final class EmptyStringToVisibilityConverter {
    var emptyValue: Visibility = .collapsed
    var nonEmptyValue: Visibility = .visible

    func convert(_ text: String) -> Visibility {
        text.isEmpty ? emptyValue : nonEmptyValue
    }
}

struct ListDetailItem {
    let title: String
    let text: String
    let dateCreated: Date

    var dateCreatedFormatted: String {
        Self.dateFormatter.string(from: dateCreated)
    }

    // 上游的日期是不带时区的钟面值：两端都按 UTC，时区不会挪动它们。上游的格式串是 .NET 的（"h:mm tt"），
    // Foundation 用 Unicode 的字母，AM/PM 是 a。
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "MMM d, yyyy h:mm a"
        return formatter
    }()
}

private func utcDate(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
    var components = DateComponents()
    components.year = year
    components.month = month
    components.day = day
    components.hour = hour
    components.minute = minute
    components.timeZone = TimeZone(secondsFromGMT: 0)
    return Foundation.Calendar(identifier: .gregorian).date(from: components)!
}

enum BindingSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [betweenControls(), propertyInCodeBehind(), functionBind(), converter(), viewModel(), targetNullValue(), collection()]
    }

    private static func betweenControls() -> ControlExample {
        ControlExample(
            header: tr("Binding between controls"),
            prose: """
                <StackPanel Spacing="12">
                    <RichTextBlock>
                        <Paragraph FontWeight="SemiBold">Key concepts</Paragraph>
                        <Paragraph>• Target: The property of a control to which data is bound (e.g., Text, Background, Visibility).</Paragraph>
                        <Paragraph>• Source: The data being bound, such as a property in a class, another control, or a static resource.</Paragraph>
                        <Paragraph>• Binding Modes:</Paragraph>
                        <Paragraph xml:space="preserve">    ◦ OneWay updates the target when the source changes.</Paragraph>
                        <Paragraph xml:space="preserve">    ◦ TwoWay updates both the target and the source.</Paragraph>
                        <Paragraph xml:space="preserve">    ◦ OneTime sets the target once and does not update afterward.</Paragraph>
                    </RichTextBlock>

                    <RichTextBlock>
                        <Paragraph>
                            <Run Text="Learn more about the differences between"/>
                            <Run FontFamily="Consolas" Text="x:Bind"/>
                            <Run Text="and"/>
                            <Run FontFamily="Consolas" Text="Binding"/>
                            <Run Text="by visiting"/>
                            <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/develop/data-binding/data-binding-in-depth#xbind-and-binding-feature-comparison">Microsoft Learn</Hyperlink>.
                        </Paragraph>
                    </RichTextBlock>

                    <InfoBar IsOpen="True" IsClosable="False" Severity="Informational" HorizontalAlignment="Left"
                             Message="The samples on this page bind with x:Bind upstream. Markup here is loaded at runtime and has no compiled bindings, so each sample makes the same update in Swift."/>
                </StackPanel>
                """,
            xaml: """
                <StackPanel Spacing="12">
                    <Grid ColumnSpacing="12">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="Auto"/>
                            <ColumnDefinition Width="Auto"/>
                            <ColumnDefinition Width="Auto"/>
                        </Grid.ColumnDefinitions>

                        <StackPanel Grid.Column="0" Spacing="8">
                            <TextBlock FontWeight="SemiBold" Text="OneWay binding"/>
                            <TextBox Name="SourceTextBoxOneWay" MinWidth="380" HorizontalAlignment="Left" PlaceholderText="Enter text here"/>
                            <TextBox Name="TargetTextBoxOneWay" MinWidth="380" HorizontalAlignment="Left" PlaceholderText="Mirrors above text"/>
                        </StackPanel>

                        <AppBarSeparator Grid.Column="1"/>

                        <StackPanel Grid.Column="2" Spacing="8">
                            <TextBlock FontWeight="SemiBold" Text="TwoWay binding"/>
                            <TextBox Name="SourceTextBoxTwoWay" MinWidth="380" HorizontalAlignment="Left" PlaceholderText="Enter text here"/>
                            <TextBox Name="TargetTextBoxTwoWay" MinWidth="380" HorizontalAlignment="Left" PlaceholderText="Mirrors and edits above text"/>
                        </StackPanel>
                    </Grid>
                    <RichTextBlock>
                        <Paragraph>
                            <Run Text="In"/>
                            <Run FontWeight="Semibold" Text="OneWay"/>
                            <Run Text="binding mode, changes in the source (SourceTextBox) are reflected in the target, but not vice versa."/>
                        </Paragraph>
                        <Paragraph>
                            <Run Text="In"/>
                            <Run FontWeight="Semibold" Text="TwoWay"/>
                            <Run Text="binding mode, changes in either box update the other."/>
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let source = try root.findName("SourceTextBoxOneWay") as! TextBox
                let target = try root.findName("TargetTextBoxOneWay") as! TextBox

                // OneWay: the target mirrors the source. x:Bind is code generated by the XAML compiler; markup loaded at
                // runtime has no bindings, so the source's TextChanged event updates the target.
                source.textChanged.addHandler { sender, _ in
                    target.text = (sender as! TextBox).text
                }

                let sourceTwoWay = try root.findName("SourceTextBoxTwoWay") as! TextBox
                let targetTwoWay = try root.findName("TargetTextBoxTwoWay") as! TextBox

                // TwoWay: either box updates the other. Setting the same text again raises no TextChanged, so the echo stops
                // by itself; the box being edited in is left alone. The other box is looked up by name so no handler captures it.
                let mirror = { (box: TextBox, _ name: String) in
                    guard let other = try? box.findName(name) as? TextBox, other.focusState == .unfocused else { return }
                    other.text = box.text
                }
                sourceTwoWay.textChanged.addHandler { sender, _ in mirror(sender as! TextBox, "TargetTextBoxTwoWay") }
                targetTwoWay.textChanged.addHandler { sender, _ in mirror(sender as! TextBox, "SourceTextBoxTwoWay") }
                """,
            wire: { root in
                let source = try root.findName("SourceTextBoxOneWay") as! TextBox
                let target = try root.findName("TargetTextBoxOneWay") as! TextBox
                source.textChanged.addHandler { sender, _ in
                    target.text = (sender as! TextBox).text
                }
                let sourceTwoWay = try root.findName("SourceTextBoxTwoWay") as! TextBox
                let targetTwoWay = try root.findName("TargetTextBoxTwoWay") as! TextBox
                let mirror = { (box: TextBox, _ name: String) in
                    guard let other = try? box.findName(name) as? TextBox, other.focusState == .unfocused else { return }
                    other.text = box.text
                }
                sourceTwoWay.textChanged.addHandler { sender, _ in mirror(sender as! TextBox, "TargetTextBoxTwoWay") }
                targetTwoWay.textChanged.addHandler { sender, _ in mirror(sender as! TextBox, "SourceTextBoxTwoWay") }
            })
    }

    private static func propertyInCodeBehind() -> ControlExample {
        ControlExample(
            header: tr("Binding to a property in code-behind"),
            xaml: """
                <StackPanel Spacing="8">
                    <TextBlock Name="Greeting" FontSize="24" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel

                let greetingMessage = "Hello, WinUI 3!"

                // x:Bind reads the property when the page is built; here the text is assigned from it.
                let greeting = try root.findName("Greeting") as! TextBlock
                greeting.text = greetingMessage
                """,
            wire: { root in
                let greetingMessage = "Hello, WinUI 3!"
                let greeting = try root.findName("Greeting") as! TextBlock
                greeting.text = greetingMessage
            })
    }

    private static func functionBind() -> ControlExample {
        ControlExample(
            header: tr("Using a function in x:Bind"),
            xaml: """
                <StackPanel Spacing="8">
                    <DatePicker Name="DatePickerControl" Header="Select a date"/>
                    <TextBlock Name="Output"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let output = try root.findName("Output") as! TextBlock
                let datePicker = try root.findName("DatePickerControl") as! DatePicker

                // The function upstream binds to. DateTime is WinRT's; Foundation formats it.
                let formatDate = { (date: DateTime?) in
                    guard let date else { return "No date selected" }
                    let formatter = DateFormatter()
                    formatter.dateFormat = "EEEE, MMMM d, yyyy"
                    return "Selected date is: " + formatter.string(from: date.date)
                }

                output.text = formatDate(datePicker.selectedDate)
                datePicker.selectedDateChanged.addHandler { sender, _ in
                    output.text = formatDate(sender?.selectedDate)
                }
                """,
            wire: { root in
                let output = try root.findName("Output") as! TextBlock
                let datePicker = try root.findName("DatePickerControl") as! DatePicker
                let formatDate = { (date: DateTime?) in
                    guard let date else { return "No date selected" }
                    let formatter = DateFormatter()
                    formatter.dateFormat = "EEEE, MMMM d, yyyy"
                    return "Selected date is: " + formatter.string(from: date.date)
                }
                output.text = formatDate(datePicker.selectedDate)
                datePicker.selectedDateChanged.addHandler { sender, _ in
                    output.text = formatDate(sender?.selectedDate)
                }
            })
    }

    private static func converter() -> ControlExample {
        ControlExample(
            header: tr("Using a converter in Binding"),
            xaml: """
                <StackPanel Spacing="8">
                    <TextBox Name="InputTextBox" Width="300" Header="Enter Text:"/>
                    <TextBlock Name="Output" Text="The input is not empty." Visibility="Collapsed"/>
                </StackPanel>
                """,
            swift: """
                // A converter for {Binding, Converter=...} implements IValueConverter. Without bindings it is an ordinary
                // type whose convert is called directly.
                final class EmptyStringToVisibilityConverter {
                    // Visibility value when the input string is empty or null
                    var emptyValue: Visibility = .collapsed
                    // Visibility value when the input string is non-empty
                    var nonEmptyValue: Visibility = .visible

                    func convert(_ text: String) -> Visibility {
                        text.isEmpty ? emptyValue : nonEmptyValue
                    }
                }

                let root = try XamlReader.load(xaml) as! StackPanel
                let input = try root.findName("InputTextBox") as! TextBox
                let output = try root.findName("Output") as! TextBlock
                let converter = EmptyStringToVisibilityConverter()
                input.textChanged.addHandler { sender, _ in
                    output.visibility = converter.convert((sender as! TextBox).text)
                }
                """,
            wire: { root in
                let input = try root.findName("InputTextBox") as! TextBox
                let output = try root.findName("Output") as! TextBlock
                let converter = EmptyStringToVisibilityConverter()
                input.textChanged.addHandler { sender, _ in
                    output.visibility = converter.convert((sender as! TextBox).text)
                }
            })
    }

    private static func viewModel() -> ControlExample {
        ControlExample(
            header: tr("Binding to a view model"),
            xaml: """
                <StackPanel Spacing="8">
                    <TextBlock FontWeight="SemiBold" Text="Title:"/>
                    <TextBlock Name="Title" FontSize="16"/>
                    <TextBlock FontWeight="SemiBold" Text="Description:"/>
                    <TextBlock Name="Description" FontSize="16"/>
                </StackPanel>
                """,
            swift: #"""
                // A view model is observable: the Swift counterpart of INotifyPropertyChanged.
                @Observable
                final class ExampleViewModel {
                    var title = ""
                    var description = ""
                    var nullString: String?
                }

                let root = try XamlReader.load(xaml) as! StackPanel
                let viewModel = ExampleViewModel()
                viewModel.title = "Welcome to WinUI 3"
                viewModel.description = "This is an example of binding to a view model."
                let titleText = try root.findName("Title") as! TextBlock
                let descriptionText = try root.findName("Description") as! TextBlock

                // Upstream sets DataContext and binds with {Binding Title}. The view model still goes into DataContext, which
                // keeps it alive with the example; a OneWay binding is an observation that refreshes the texts. It ends by
                // itself when the view model is released with the example.
                root.dataContext = viewModel
                startObserving { [weak viewModel] in (viewModel?.title, viewModel?.description) } onChanged: { [weak viewModel] _ in
                    guard let viewModel else { return false }
                    titleText.text = viewModel.title
                    descriptionText.text = viewModel.description
                    return true
                }
                """#,
            wire: { root in
                let viewModel = ExampleViewModel()
                viewModel.title = "Welcome to WinUI 3"
                viewModel.description = "This is an example of binding to a view model."
                let titleText = try root.findName("Title") as! TextBlock
                let descriptionText = try root.findName("Description") as! TextBlock
                root.dataContext = viewModel
                startObserving { [weak viewModel] in
                    (viewModel?.title, viewModel?.description)
                } onChanged: { [weak viewModel] _ in
                    guard let viewModel else { return false }
                    titleText.text = viewModel.title
                    descriptionText.text = viewModel.description
                    return true
                }
            })
    }

    private static func targetNullValue() -> ControlExample {
        ControlExample(
            header: tr("Binding with TargetNullValue"),
            prose: """
                <InfoBar Title="MVVM Toolkit" IsOpen="True" IsClosable="False" Severity="Informational"
                         Message="The MVVM Toolkit, part of the .NET Community Toolkit, is designed to simplify the implementation of the Model-View-ViewModel (MVVM) pattern in applications. The toolkit includes a sample app to demonstrate its features and usage.">
                    <InfoBar.ActionButton>
                        <HyperlinkButton Content="Go to the MVVM Toolkit repository" NavigateUri="https://github.com/CommunityToolkit/MVVM-Samples"/>
                    </InfoBar.ActionButton>
                </InfoBar>
                """,
            xaml: """
                <StackPanel Spacing="8">
                    <TextBlock Name="Output"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let output = try root.findName("Output") as! TextBlock

                // Upstream: Text="{x:Bind ViewModel.NullString, Mode=OneWay, TargetNullValue='Anonymous User'}".
                // TargetNullValue is what to show for a null source, which is nil-coalescing here.
                let viewModel = ExampleViewModel()
                viewModel.nullString = nil
                output.text = viewModel.nullString ?? "Anonymous User"
                """,
            wire: { root in
                // TODO: 上游的 ViewModel 把 NullString 初始化为空串（不是 null），它这一行是空的；这里置为 nil，让 TargetNullValue 的效果看得见。
                let output = try root.findName("Output") as! TextBlock
                let viewModel = ExampleViewModel()
                viewModel.nullString = nil
                output.text = viewModel.nullString ?? "Anonymous User"
            })
    }

    private static func collection() -> ControlExample {
        ControlExample(
            header: tr("Binding a collection with data templates"),
            xaml: """
                <Grid ColumnSpacing="16" MinHeight="250">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="200"/>
                        <ColumnDefinition Width="*"/>
                    </Grid.ColumnDefinitions>

                    <ListView Name="ListDetailListView" BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}" BorderThickness="1" CornerRadius="4"
                              SelectionMode="Single">
                        <ListView.ItemTemplate>
                            <DataTemplate>
                                <StackPanel Padding="4" Spacing="2">
                                    <TextBlock Name="Title" FontWeight="SemiBold"/>
                                    <TextBlock Name="Date" Foreground="{ThemeResource TextFillColorSecondaryBrush}"
                                               Style="{ThemeResource CaptionTextBlockStyle}"/>
                                </StackPanel>
                            </DataTemplate>
                        </ListView.ItemTemplate>
                    </ListView>

                    <StackPanel Grid.Column="1" Padding="16" Spacing="8">
                        <TextBlock Name="DetailTitle" FontSize="20" FontWeight="SemiBold" TextWrapping="Wrap"/>
                        <TextBlock Name="DetailDate" Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{ThemeResource CaptionTextBlockStyle}"/>
                        <TextBlock Name="DetailText" TextWrapping="Wrap"/>
                    </StackPanel>
                </Grid>
                """,
            swift: #"""
                struct ListDetailItem {
                    let title: String
                    let text: String
                    let dateCreated: Date
                    var dateCreatedFormatted: String {
                        Self.dateFormatter.string(from: dateCreated)   // MMM d, yyyy h:mm a
                    }
                }

                let items = [
                    ListDetailItem(
                        title: "Item 1",
                        text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer id facilisis lectus. Cras nec convallis ante, quis pulvinar tellus.",
                        dateCreated: utcDate(2025, 6, 15, 9, 30)),
                    // Item 2 to Item 4
                ]

                let root = try XamlReader.load(xaml) as! Grid
                let list = try root.findName("ListDetailListView") as! ListView
                let detailTitle = try root.findName("DetailTitle") as! TextBlock
                let detailDate = try root.findName("DetailDate") as! TextBlock
                let detailText = try root.findName("DetailText") as! TextBlock

                // The ItemTemplate has no x:Bind: its TextBlocks are filled from the item when a container is prepared.
                list.prepareContainers { item, root in
                    guard let item = item as? ListDetailItem else { return }
                    root.textBlock("Title").text = item.title
                    root.textBlock("Date").text = item.dateCreatedFormatted
                }

                // The detail panel shows the selected item (upstream: DataContext bound to SelectedItem).
                list.selectionChanged.addHandler { sender, _ in
                    let item = (sender as! ListView).selectedItem as? ListDetailItem
                    detailTitle.text = item?.title ?? ""
                    detailDate.text = item?.dateCreatedFormatted ?? ""
                    detailText.text = item?.text ?? ""
                }
                list.itemsSource = items(items)
                """#,
            wire: { root in
                let list = try root.findName("ListDetailListView") as! ListView
                let detailTitle = try root.findName("DetailTitle") as! TextBlock
                let detailDate = try root.findName("DetailDate") as! TextBlock
                let detailText = try root.findName("DetailText") as! TextBlock
                list.prepareContainers { item, root in
                    guard let item = item as? ListDetailItem else { return }
                    root.textBlock("Title").text = item.title
                    root.textBlock("Date").text = item.dateCreatedFormatted
                }
                list.selectionChanged.addHandler { sender, _ in
                    let item = (sender as! ListView).selectedItem as? ListDetailItem
                    detailTitle.text = item?.title ?? ""
                    detailDate.text = item?.dateCreatedFormatted ?? ""
                    detailText.text = item?.text ?? ""
                }
                list.itemsSource = items(listDetailItems)
            })
    }

    private static let listDetailItems = [
        ListDetailItem(
            title: "Item 1",
            text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer id facilisis lectus. Cras nec convallis ante, quis pulvinar tellus.",
            dateCreated: utcDate(2025, 6, 15, 9, 30)),
        ListDetailItem(
            title: "Item 2",
            text: "Quisque accumsan pretium ligula in faucibus. Mauris sollicitudin augue vitae lorem cursus condimentum quis ac mauris.",
            dateCreated: utcDate(2025, 7, 22, 14, 15)),
        ListDetailItem(
            title: "Item 3",
            text: "Ut consequat magna luctus justo egestas vehicula. Integer pharetra risus libero, et posuere justo mattis et.",
            dateCreated: utcDate(2025, 8, 3, 11, 0)),
        ListDetailItem(
            title: "Item 4",
            text: "Duis facilisis, quam ut laoreet commodo, elit ex aliquet massa, non varius tellus lectus et nunc.",
            dateCreated: utcDate(2025, 9, 10, 16, 45)),
    ]
}
