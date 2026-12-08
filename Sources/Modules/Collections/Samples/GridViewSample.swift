import ControlsModule
import RsUI
import WinUI

/// GridView 的示例，对应上游 Samples/GridView/GridViewPage.xaml。上游用 x:Bind 把模板绑到 CustomDataObject，
/// 用 Substitutions 让显示的源码跟着选项变；这里的模板在代码里填，源码是静态的。
enum GridViewSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            basic(),
            layoutCustomization(),
            content(),
        ]
    }

    private static func basic() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("Basic GridView with Simple DataTemplate"),
            xaml: """
                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                        <DataTemplate x:Key="ImageTemplate">
                            <Image Name="Image" Width="190" Height="130" AutomationProperties.AccessibilityView="Raw"/>
                        </DataTemplate>
                    </StackPanel.Resources>
                    <TextBlock Margin="0,0,0,15">
                        This is a basic GridView that has the full source code below.<LineBreak/>
                        Other samples on this page display only the additional markup needed to customize the specific GridView.
                    </TextBlock>
                    <GridView
                        Name="BasicGridView"
                        IsItemClickEnabled="True"
                        ItemTemplate="{StaticResource ImageTemplate}"
                        SelectionMode="Single"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let output = TextBlock()
                let gridView = try root.findName("BasicGridView") as! GridView

                // Sample data: Models/SampleData.swift
                gridView.itemsSource = items(CustomDataObject.getDataObjects())
                // The template has no bindings; the container is filled when it is prepared
                gridView.prepareContainers { item, root in
                    guard let item = item as? CustomDataObject else { return }
                    fill(item, in: root)
                }
                gridView.itemClick.addHandler { _, args in
                    guard let item = args?.clickedItem as? CustomDataObject else { return }
                    output.text = "You clicked " + item.title + "."
                }
                """,
            output: output,
            wire: { root in
                let gridView = try root.findName("BasicGridView") as! GridView
                gridView.itemsSource = items(CustomDataObject.getDataObjects())
                gridView.prepareContainers { item, root in
                    guard let item = item as? CustomDataObject else { return }
                    fill(item, in: root)
                }
                gridView.itemClick.addHandler { _, args in
                    guard let item = args?.clickedItem as? CustomDataObject else { return }
                    output.text = "You clicked " + item.title + "."
                }
            })
    }

    /// 三个 NumberBox 分别改列间距、行间距和每行的项数。
    private static func layoutCustomization() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("GridView with Layout Customization"),
            xaml: """
                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                        <DataTemplate x:Key="ImageOverlayTemplate">
                            <Grid Width="100">
                                <Image Name="Image" Stretch="UniformToFill"/>
                                <StackPanel
                                    Height="40"
                                    Padding="5,1,5,1"
                                    VerticalAlignment="Bottom"
                                    Background="{ThemeResource SystemControlBackgroundBaseMediumBrush}"
                                    Opacity=".75"
                                    Orientation="Vertical">
                                    <TextBlock Name="Title" Foreground="{ThemeResource SystemControlForegroundAltHighBrush}"/>
                                    <StackPanel Orientation="Horizontal">
                                        <TextBlock
                                            Name="Likes"
                                            Foreground="{ThemeResource SystemControlForegroundAltHighBrush}"
                                            Style="{ThemeResource CaptionTextBlockStyle}"/>
                                        <TextBlock
                                            Foreground="{ThemeResource SystemControlForegroundAltHighBrush}"
                                            Style="{ThemeResource CaptionTextBlockStyle}"
                                            Text=" Likes"/>
                                    </StackPanel>
                                </StackPanel>
                            </Grid>
                        </DataTemplate>
                    </StackPanel.Resources>
                    <TextBlock Margin="0,0,0,15" TextWrapping="Wrap">
                        Use the options on the right to control different layout customizations to the GridView below.
                    </TextBlock>
                    <GridView Name="StyledGrid" ItemTemplate="{StaticResource ImageOverlayTemplate}">
                        <GridView.ItemContainerStyle>
                            <Style BasedOn="{ThemeResource DefaultGridViewItemStyle}" TargetType="GridViewItem">
                                <Setter Property="Margin" Value="5"/>
                            </Style>
                        </GridView.ItemContainerStyle>
                        <GridView.ItemsPanel>
                            <ItemsPanelTemplate>
                                <ItemsWrapGrid MaximumRowsOrColumns="3" Orientation="Horizontal"/>
                            </ItemsPanelTemplate>
                        </GridView.ItemsPanel>
                    </GridView>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let gridView = try root.findName("StyledGrid") as! GridView
                let columnSpace: NumberBox = options.requireElement("ColumnSpace")
                let rowSpace: NumberBox = options.requireElement("RowSpace")
                let wrapItemCount: NumberBox = options.requireElement("WrapItemCount")

                gridView.itemsSource = items(CustomDataObject.getDataObjects())
                gridView.prepareContainers { item, root in
                    guard let item = item as? CustomDataObject else { return }
                    fill(item, in: root)
                }
                let applySpacing = { (gridView: GridView) in
                    let column = Double(int32(columnSpace.value)), row = Double(int32(rowSpace.value))
                    let spacing = Thickness(left: column, top: row, right: column, bottom: column)
                    for index in 0..<gridView.items.count {
                        (try? gridView.containerFromIndex(Int32(index)) as? GridViewItem)?.margin = spacing
                    }
                }
                // The ItemsWrapGrid only exists once the GridView has its template
                gridView.loaded.addHandler { sender, _ in
                    guard let gridView = sender as? GridView else { return }
                    applySpacing(gridView)
                    let wrapGrid = gridView.itemsPanelRoot as? ItemsWrapGrid
                    wrapItemCount.valueChanged.addHandler { _, args in wrapGrid?.maximumRowsOrColumns = int32(args?.newValue ?? 0) }
                }
                columnSpace.valueChanged.addHandler { _, _ in applySpacing(gridView) }
                rowSpace.valueChanged.addHandler { _, _ in applySpacing(gridView) }
                """,
            options: options,
            wire: { root in
                let gridView = try root.findName("StyledGrid") as! GridView
                let columnSpace: NumberBox = options.requireElement("ColumnSpace")
                let rowSpace: NumberBox = options.requireElement("RowSpace")
                let wrapItemCount: NumberBox = options.requireElement("WrapItemCount")
                gridView.itemsSource = items(CustomDataObject.getDataObjects())
                gridView.prepareContainers { item, root in
                    guard let item = item as? CustomDataObject else { return }
                    fill(item, in: root)
                }
                let applySpacing = { (gridView: GridView) in
                    let column = Double(int32(columnSpace.value))
                    let row = Double(int32(rowSpace.value))
                    let spacing = Thickness(left: column, top: row, right: column, bottom: column)
                    for index in 0..<gridView.items.count {
                        (try? gridView.containerFromIndex(Int32(index)) as? GridViewItem)?.margin = spacing
                    }
                }
                gridView.loaded.addHandler { sender, _ in
                    guard let gridView = sender as? GridView else { return }
                    applySpacing(gridView)
                    let wrapGrid = gridView.itemsPanelRoot as? ItemsWrapGrid
                    wrapItemCount.valueChanged.addHandler { _, args in
                        wrapGrid?.maximumRowsOrColumns = int32(args?.newValue ?? 0)
                    }
                }
                columnSpace.valueChanged.addHandler { _, _ in applySpacing(gridView) }
                rowSpace.valueChanged.addHandler { _, _ in applySpacing(gridView) }
            })
    }

    /// 选项栏：ItemTemplate 四选一、Reverse FlowDirection、拖放相关的三个开关和 SelectionMode。
    private static func content() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: contentOptionsXAML)
        let clickOutput = TextBlock()
        let selectionOutput = TextBlock()
        let outputs = StackPanel()
        outputs.children.append(clickOutput)
        outputs.children.append(selectionOutput)
        return ControlExample(
            header: tr("Content inside of a GridView."),
            xaml: """
                <Grid
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <Grid.Resources>
                        <DataTemplate x:Key="ImageTemplate">
                            <Image Name="Image" Width="190" Height="130" AutomationProperties.AccessibilityView="Raw"/>
                        </DataTemplate>
                        <DataTemplate x:Key="IconTextTemplate">
                            <RelativePanel Width="280" MinHeight="160">
                                <Image
                                    Name="Image"
                                    Width="18"
                                    Margin="0,4,0,0"
                                    RelativePanel.AlignLeftWithPanel="True"
                                    RelativePanel.AlignTopWithPanel="True"
                                    Stretch="Uniform"/>
                                <TextBlock
                                    Name="Title"
                                    Margin="8,0,0,0"
                                    RelativePanel.AlignTopWithPanel="True"
                                    RelativePanel.RightOf="Image"
                                    Style="{StaticResource BaseTextBlockStyle}"/>
                                <TextBlock
                                    Name="Description"
                                    Margin="0,4,8,0"
                                    RelativePanel.Below="Title"
                                    Style="{StaticResource CaptionTextBlockStyle}"
                                    TextTrimming="WordEllipsis"
                                    TextWrapping="Wrap"/>
                            </RelativePanel>
                        </DataTemplate>
                        <DataTemplate x:Key="ImageTextTemplate">
                            <Grid Width="280">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="Auto"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>
                                <Image Name="Image" Height="100" VerticalAlignment="Top" Stretch="Fill"/>
                                <StackPanel Grid.Column="1" Margin="8,0,0,8">
                                    <TextBlock Name="Title" Margin="0,0,0,8" Style="{ThemeResource SubtitleTextBlockStyle}"/>
                                    <StackPanel Orientation="Horizontal">
                                        <TextBlock Name="Views" Style="{ThemeResource CaptionTextBlockStyle}"/>
                                        <TextBlock Style="{ThemeResource CaptionTextBlockStyle}" Text=" Views "/>
                                    </StackPanel>
                                    <StackPanel Orientation="Horizontal">
                                        <TextBlock Name="Likes" Style="{ThemeResource CaptionTextBlockStyle}"/>
                                        <TextBlock Style="{ThemeResource CaptionTextBlockStyle}" Text=" Likes"/>
                                    </StackPanel>
                                </StackPanel>
                            </Grid>
                        </DataTemplate>
                        <DataTemplate x:Key="TextTemplate">
                            <StackPanel Width="240" Orientation="Horizontal">
                                <TextBlock Name="Title" Margin="8,0,0,0" Style="{StaticResource TitleTextBlockStyle}"/>
                            </StackPanel>
                        </DataTemplate>
                    </Grid.Resources>
                    <GridView
                        Name="ContentGridView"
                        FlowDirection="LeftToRight"
                        ItemTemplate="{StaticResource ImageTemplate}"/>
                </Grid>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! Grid
                let clickOutput = TextBlock()
                let selectionOutput = TextBlock()
                let gridView = try root.findName("ContentGridView") as! GridView
                let templatePicker: RadioButtons = options.requireElement("TemplatePicker")
                let reverseFlow: ToggleButton = options.requireElement("ReverseFlow")
                let itemClickBox: CheckBox = options.requireElement("ItemClickCheckBox")
                let dragBox: CheckBox = options.requireElement("DragCheckBox")
                let reorderBox: CheckBox = options.requireElement("ReorderCheckBox")
                let dropBox: CheckBox = options.requireElement("DropCheckBox")
                let selectionModeBox: ComboBox = options.requireElement("SelectionModeBox")
                let templates = ["ImageTemplate", "IconTextTemplate", "ImageTextTemplate", "TextTemplate"]
                let selectionModes: [ListViewSelectionMode] = [.none, .single, .multiple, .extended]

                // Reordering by drag moves the items in the source itself, which a plain items(...) is not
                gridView.itemsSource = observableItems(CustomDataObject.getDataObjects())
                // One fill for all four templates: each is filled for the named elements it has
                gridView.prepareContainers { item, root in
                    guard let item = item as? CustomDataObject else { return }
                    fill(item, in: root)
                }
                templatePicker.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as? RadioButtons)?.selectedIndex ?? 0)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard templates.indices.contains(index) else { return }
                    gridView.itemTemplate = root.resources.lookup(templates[index]) as? DataTemplate
                }
                reverseFlow.click.addHandler { _, _ in
                    gridView.flowDirection = gridView.flowDirection == .leftToRight ? .rightToLeft : .leftToRight
                }
                itemClickBox.click.addHandler { sender, _ in
                    clickOutput.text = ""
                    gridView.isItemClickEnabled = (sender as? CheckBox)?.isChecked == true
                }
                let toggle = { (box: CheckBox, set: @escaping (Bool) -> Void) in
                    box.checked.addHandler { _, _ in set(true) }
                    box.unchecked.addHandler { _, _ in set(false) }
                }
                toggle(dragBox) { gridView.canDragItems = $0 }
                toggle(reorderBox) { gridView.canReorderItems = $0 }
                toggle(dropBox) { gridView.allowDrop = $0 }
                selectionModeBox.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as? ComboBox)?.selectedIndex ?? 0)
                    gridView.selectionMode = selectionModes[index]
                }
                gridView.itemClick.addHandler { _, args in
                    guard let item = args?.clickedItem as? CustomDataObject else { return }
                    clickOutput.text = "You clicked " + item.title + "."
                }
                gridView.selectionChanged.addHandler { sender, _ in
                    let count = (sender as? GridView)?.selectedItems.count ?? 0
                    selectionOutput.text = "You have selected \(count) item(s)."
                }
                """#,
            output: outputs,
            options: options,
            wire: { root in
                let gridView = try root.findName("ContentGridView") as! GridView
                let templatePicker: RadioButtons = options.requireElement("TemplatePicker")
                let reverseFlow: ToggleButton = options.requireElement("ReverseFlow")
                let itemClickBox: CheckBox = options.requireElement("ItemClickCheckBox")
                let dragBox: CheckBox = options.requireElement("DragCheckBox")
                let reorderBox: CheckBox = options.requireElement("ReorderCheckBox")
                let dropBox: CheckBox = options.requireElement("DropCheckBox")
                let selectionModeBox: ComboBox = options.requireElement("SelectionModeBox")
                let templates = ["ImageTemplate", "IconTextTemplate", "ImageTextTemplate", "TextTemplate"]
                let selectionModes: [ListViewSelectionMode] = [.none, .single, .multiple, .extended]
                gridView.itemsSource = observableItems(CustomDataObject.getDataObjects())
                gridView.prepareContainers { item, root in
                    guard let item = item as? CustomDataObject else { return }
                    fill(item, in: root)
                }
                templatePicker.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as? RadioButtons)?.selectedIndex ?? 0)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard templates.indices.contains(index) else { return }
                    gridView.itemTemplate = root.resources.lookup(templates[index]) as? DataTemplate
                }
                reverseFlow.click.addHandler { _, _ in
                    gridView.flowDirection = gridView.flowDirection == .leftToRight ? .rightToLeft : .leftToRight
                }
                itemClickBox.click.addHandler { sender, _ in
                    clickOutput.text = ""
                    gridView.isItemClickEnabled = (sender as? CheckBox)?.isChecked == true
                }
                let toggle = { (box: CheckBox, set: @escaping (Bool) -> Void) in
                    box.checked.addHandler { _, _ in set(true) }
                    box.unchecked.addHandler { _, _ in set(false) }
                }
                toggle(dragBox) { gridView.canDragItems = $0 }
                toggle(reorderBox) { gridView.canReorderItems = $0 }
                toggle(dropBox) { gridView.allowDrop = $0 }
                selectionModeBox.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as? ComboBox)?.selectedIndex ?? 0)
                    gridView.selectionMode = selectionModes[index]
                }
                gridView.itemClick.addHandler { _, args in
                    guard let item = args?.clickedItem as? CustomDataObject else { return }
                    clickOutput.text = "You clicked " + item.title + "."
                }
                gridView.selectionChanged.addHandler { sender, _ in
                    let count = (sender as? GridView)?.selectedItems.count ?? 0
                    selectionOutput.text = "You have selected \(count) item(s)."
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
            <NumberBox Name="ColumnSpace" AutomationProperties.Name="Space between columns" Header="Space between columns"
                       Maximum="100" Minimum="0" Value="5" SpinButtonPlacementMode="Inline" SmallChange="1"
                       HorizontalAlignment="Stretch" MaxWidth="250" Margin="0,0,0,16"/>
            <NumberBox Name="RowSpace" AutomationProperties.Name="Space between rows" Header="Space between rows"
                       Maximum="100" Minimum="0" Value="5" SpinButtonPlacementMode="Inline" SmallChange="1"
                       HorizontalAlignment="Stretch" MaxWidth="250" Margin="0,0,0,16"/>
            <NumberBox Name="WrapItemCount" AutomationProperties.Name="Maximum number of items before wrapping"
                       Header="Maximum number of items before wrapping" Maximum="8" Minimum="1" Value="3"
                       SpinButtonPlacementMode="Inline" SmallChange="1" HorizontalAlignment="Stretch" MaxWidth="250" Margin="0,0,0,16"/>
        </StackPanel>
        """

    private static let contentOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
            <RadioButtons Name="TemplatePicker" Header="ItemTemplate" SelectedIndex="0">
                <RadioButton Content="Image" GroupName="Template" IsChecked="True"/>
                <RadioButton Content="Icon/Text" GroupName="Template"/>
                <RadioButton Content="Image/Text" GroupName="Template"/>
                <RadioButton Content="Text" GroupName="Template"/>
            </RadioButtons>
            <StackPanel>
                <ToggleButton Name="ReverseFlow" Margin="0,8,0,0" Content="Reverse FlowDirection"/>
                <TextBlock Margin="0,18,0,10" Text="GridView Properties"/>
                <TextBlock MaxWidth="150" FontSize="13" TextWrapping="Wrap">
                    In order to drag, drop, and reorder items within the GridView, make sure the last three boxes are checked below.
                </TextBlock>
                <TextBlock MaxWidth="150" FontSize="13" TextWrapping="Wrap">
                    Turning on IsItemClickEnabled will allow the user to click on an item (and print output below the GridView), regardless of selection mode.
                </TextBlock>
                <CheckBox Name="ItemClickCheckBox" Content="IsItemClickEnabled"/>
                <CheckBox Name="DragCheckBox" Content="CanDragItems"/>
                <CheckBox Name="ReorderCheckBox" Content="CanReorderItems"/>
                <CheckBox Name="DropCheckBox" Content="AllowDrop"/>
                <ComboBox Name="SelectionModeBox" Margin="0,12,0,0" Header="SelectionMode" SelectedIndex="1">
                    <x:String>None</x:String>
                    <x:String>Single</x:String>
                    <x:String>Multiple</x:String>
                    <x:String>Extended</x:String>
                </ComboBox>
            </StackPanel>
        </StackPanel>
        """
}
