import ControlsModule
import RsUI
import WinUI

/// Templates 的示例，对应上游 Samples/Templates/TemplatesPage.xaml。
/// 第三个示例上游用实验性的 DataTemplate 构造器（传入生成元素的函数）在代码里建模板，投影里只有默认构造器，这里从标记加载。
/// TODO: 上游第四个示例切换布局时会换掉显示的源码（Example3.Xaml），这里的源码是静态的，同 ControlExample 的 Substitutions TODO。
enum TemplatesSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [controlTemplate(), dataTemplate(), dataTemplateInCode(), itemsPanelTemplate()]
    }

    private static func controlTemplate() -> ControlExample {
        ControlExample(
            header: tr("Customize the look of a TextBox with a ControlTemplate"),
            prose: """
                <StackPanel Spacing="12">
                    <RichTextBlock>
                        <Paragraph FontWeight="SemiBold">Placement of Templates</Paragraph>
                        <Paragraph>Templates can be defined at the app, page, or control level, similar to styles and resources. The placement is determined by the intended scope and reuse of the template.</Paragraph>
                    </RichTextBlock>

                    <RichTextBlock>
                        <Paragraph>There are 3 types of templates:</Paragraph>
                        <Paragraph>
                            <Run Text="• ControlTemplate: customizes the structure of a control."/>
                        </Paragraph>
                        <Paragraph>
                            <Run Text="• DataTemplate: changes how individual items are displayed in a control like a ComboBox or ListView."/>
                        </Paragraph>
                        <Paragraph>
                            <Run Text="• ItemsPanelTemplate: defines how a collection of items is laid out."/>
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            xaml: """
                <Grid xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <Grid.Resources>
                        <ControlTemplate x:Key="CustomTextBoxTemplate" TargetType="TextBox">
                            <StackPanel Spacing="8">
                                <TextBlock Text="{TemplateBinding Header}"/>
                                <Border MinWidth="200" Background="{ThemeResource CardBackgroundFillColorDefaultBrush}" BorderBrush="{TemplateBinding BorderBrush}"
                                        BorderThickness="2" CornerRadius="4">
                                    <StackPanel Margin="4" Orientation="Horizontal" Spacing="4">
                                        <SymbolIcon Symbol="Edit"/>
                                        <ScrollViewer Name="ContentElement" Padding="{TemplateBinding Padding}"
                                                      HorizontalScrollBarVisibility="{TemplateBinding ScrollViewer.HorizontalScrollBarVisibility}"
                                                      VerticalScrollBarVisibility="{TemplateBinding ScrollViewer.VerticalScrollBarVisibility}"/>
                                    </StackPanel>
                                </Border>
                            </StackPanel>
                        </ControlTemplate>
                    </Grid.Resources>
                    <TextBox Padding="8" BorderBrush="{ThemeResource AccentFillColorDefaultBrush}" Header="Enter text here"
                             Template="{StaticResource CustomTextBoxTemplate}"/>
                </Grid>
                """)
    }

    private static func dataTemplate() -> ControlExample {
        ControlExample(
            header: tr("Customize a ComboBox's ItemTemplate using a DataTemplate"),
            xaml: """
                <Grid xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <Grid.Resources>
                        <DataTemplate x:Key="CustomComboBoxItemTemplate">
                            <StackPanel Orientation="Horizontal" Spacing="8">
                                <Ellipse Width="8" Height="8" Fill="{ThemeResource AccentFillColorDefaultBrush}"/>
                                <TextBlock Text="{Binding}"/>
                            </StackPanel>
                        </DataTemplate>
                    </Grid.Resources>
                    <ComboBox Header="Options" ItemTemplate="{StaticResource CustomComboBoxItemTemplate}" SelectedIndex="0">
                        <ComboBox.Items>
                            <x:String>Option 1</x:String>
                            <x:String>Option 2</x:String>
                            <x:String>Option 3</x:String>
                        </ComboBox.Items>
                    </ComboBox>
                </Grid>
                """)
    }

    private static func dataTemplateInCode() -> ControlExample {
        ControlExample(
            header: tr("Create a DataTemplate in code (experimental)"),
            xaml: """
                <ComboBox xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Name="CodeTemplateComboBox" Header="Options" SelectedIndex="0">
                    <ComboBox.Items>
                        <x:String>Option 1</x:String>
                        <x:String>Option 2</x:String>
                        <x:String>Option 3</x:String>
                    </ComboBox.Items>
                </ComboBox>
                """,
            swift: #"""
                let comboBox = try XamlReader.load(xaml) as! ComboBox

                // Upstream passes a function that builds the elements, an experimental constructor of DataTemplate.
                // {Binding} without a path is the item itself.
                comboBox.itemTemplate = try XamlReader.load("""
                    <DataTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                        <StackPanel Orientation="Horizontal" Spacing="8">
                            <FontIcon FontSize="14" Glyph="&#xE734;"/>
                            <TextBlock Text="{Binding}"/>
                        </StackPanel>
                    </DataTemplate>
                    """) as! DataTemplate
                """#,
            wire: { root in
                let comboBox = root as! ComboBox
                comboBox.itemTemplate =
                    try XamlReader.load(
                        """
                        <DataTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                            <StackPanel Orientation="Horizontal" Spacing="8">
                                <FontIcon FontSize="14" Glyph="&#xE734;"/>
                                <TextBlock Text="{Binding}"/>
                            </StackPanel>
                        </DataTemplate>
                        """
                    ) as? DataTemplate
            })
    }

    private static func itemsPanelTemplate() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("Customize an ItemsControl with an ItemsPanelTemplate"),
            xaml: """
                <Grid xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <Grid.Resources>
                        <ItemsPanelTemplate x:Key="WrapGridTemplate">
                            <WrapGrid Orientation="Horizontal"/>
                        </ItemsPanelTemplate>

                        <ItemsPanelTemplate x:Key="StackPanelTemplate">
                            <StackPanel Orientation="Vertical"/>
                        </ItemsPanelTemplate>
                    </Grid.Resources>
                    <ScrollView>
                        <ListView Name="MyListView" HorizontalAlignment="Stretch">
                            <ListView.ItemsPanel>
                                <ItemsPanelTemplate>
                                    <WrapGrid Orientation="Horizontal"/>
                                </ItemsPanelTemplate>
                            </ListView.ItemsPanel>

                            <ListViewItem>Item 01</ListViewItem>
                            <ListViewItem>Item 02</ListViewItem>
                            <ListViewItem>Item 03</ListViewItem>
                            <ListViewItem>Item 04</ListViewItem>
                            <ListViewItem>Item 05</ListViewItem>
                            <ListViewItem>Item 06</ListViewItem>
                            <ListViewItem>Item 07</ListViewItem>
                            <ListViewItem>Item 08</ListViewItem>
                            <ListViewItem>Item 09</ListViewItem>
                            <ListViewItem>Item 10</ListViewItem>
                            <ListViewItem>Item 11</ListViewItem>
                            <ListViewItem>Item 12</ListViewItem>
                            <ListViewItem>Item 13</ListViewItem>
                            <ListViewItem>Item 14</ListViewItem>
                            <ListViewItem>Item 15</ListViewItem>
                            <ListViewItem>Item 16</ListViewItem>
                            <ListViewItem>Item 17</ListViewItem>
                            <ListViewItem>Item 18</ListViewItem>
                            <ListViewItem>Item 19</ListViewItem>
                            <ListViewItem>Item 20</ListViewItem>
                        </ListView>
                    </ScrollView>
                </Grid>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! Grid
                let listView = try root.findName("MyListView") as! ListView

                let layoutSelector = RadioButtons()
                layoutSelector.header = "Layout"
                layoutSelector.selectedIndex = 0
                for name in ["WrapGrid", "StackPanel"] {
                    let radioButton = RadioButton()
                    radioButton.content = name
                    layoutSelector.items.append(radioButton)
                }
                layoutSelector.selectionChanged.addHandler { sender, _ in
                    // A click raises SelectionChanged once with -1 before the new selection
                    let index = Int((sender as! RadioButtons).selectedIndex)
                    guard index >= 0 else { return }
                    let template = index == 0 ? "WrapGridTemplate" : "StackPanelTemplate"
                    listView.itemsPanel = root.resources.lookup(template) as? ItemsPanelTemplate
                }
                """#,
            options: options,
            stretches: true,
            wire: { root in
                let listView = try root.findName("MyListView") as! ListView
                let layoutSelector: RadioButtons = options.requireElement("Layout")
                layoutSelector.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as! RadioButtons).selectedIndex)
                    guard index >= 0 else { return }
                    let template = index == 0 ? "WrapGridTemplate" : "StackPanelTemplate"
                    listView.itemsPanel = root.resources.lookup(template) as? ItemsPanelTemplate
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <RadioButtons Name="Layout" Header="Layout" SelectedIndex="0">
                <RadioButton Content="WrapGrid" Tag="WrapGrid"/>
                <RadioButton Content="StackPanel" Tag="StackPanel"/>
            </RadioButtons>
        </StackPanel>
        """
}
