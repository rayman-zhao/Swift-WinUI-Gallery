import ControlsModule
import CppWinRT
import Foundation
import RsUI
import UWP
import WinUI
import WindowsFoundation

/// ListView 的示例，对应上游 Samples/ListView/ListViewPage.xaml。
enum ListViewSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            basic(),
            selectionSupport(),
            dragDrop(),
            groupedHeaders(),
            filtering(),
            messaging(),
            images(),
            contextMenus(),
            restoreScrollPosition(),
            scrollIntoView(),
        ]
    }

    private static func basic() -> ControlExample {
        ControlExample(
            header: tr("Basic ListView with Simple DataTemplate"),
            xaml: """
                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                        <DataTemplate x:Key="BasicListViewTemplate">
                            <TextBlock Name="Name" Margin="0,5,0,5"/>
                        </DataTemplate>
                    </StackPanel.Resources>
                    <TextBlock Margin="0,0,0,16" TextWrapping="Wrap">
                        This is a basic ListView that has the full source code below. Other samples on this page display only the additional markup needed to customize a simple ListView like this one.
                    </TextBlock>
                    <ListView
                        Name="BaseExample"
                        Width="350"
                        Height="400"
                        HorizontalAlignment="Left"
                        BorderBrush="{ThemeResource ControlStrongStrokeColorDefaultBrush}"
                        BorderThickness="1"
                        ItemTemplate="{StaticResource BasicListViewTemplate}"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let listView = try root.findName("BaseExample") as! ListView

                // Sample data: Models/SampleData.swift
                listView.showContacts(items(Contact.getContacts()))
                """,
            wire: { root in
                let listView = try root.findName("BaseExample") as! ListView
                listView.showContacts(items(Contact.getContacts()))
            })
    }

    /// 选项栏是 SelectionMode 的 ComboBox。
    private static func selectionSupport() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: selectionOptionsXAML)
        return ControlExample(
            header: tr("ListView with Selection Support"),
            xaml: """
                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                """ + "\n" + contactTemplate + "\n" + """
                        </StackPanel.Resources>
                        <RichTextBlock Margin="0,0,0,15" TextWrapping="Wrap">
                            <Paragraph>You can enable four different selection modes on the right.</Paragraph>
                            <Paragraph><Bold>None</Bold> disables selection all together.</Paragraph>
                            <Paragraph><Bold>Single</Bold> allows for only one item to be selected in the list.</Paragraph>
                            <Paragraph><Bold>Multiple</Bold> causes checkboxes to appear next to items, so that multiple items can be chosen from the list.</Paragraph>
                            <Paragraph><Bold>Extended</Bold> allows the user to select multiple items by using Ctrl+Click to select the individual items they want, or Shift+Click to select a range of contiguous items.</Paragraph>
                        </RichTextBlock>
                        <ListView
                            Name="Control2"
                            Width="400"
                            Height="400"
                            HorizontalAlignment="Left"
                            BorderBrush="{ThemeResource ControlStrongStrokeColorDefaultBrush}"
                            BorderThickness="1"
                            ItemTemplate="{StaticResource ContactListViewTemplate}"/>
                    </StackPanel>
                    """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let listView = try root.findName("Control2") as! ListView
                let selectionModeBox: ComboBox = options.requireElement("SelectionModeBox")

                listView.showContacts(items(Contact.getContacts()))
                let selectionModes: [ListViewSelectionMode] = [.none, .single, .multiple, .extended]
                selectionModeBox.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as? ComboBox)?.selectedIndex ?? 0)
                    listView.selectionMode = selectionModes[index]
                }
                """,
            options: options,
            wire: { root in
                let listView = try root.findName("Control2") as! ListView
                let selectionModeBox: ComboBox = options.requireElement("SelectionModeBox")
                listView.showContacts(items(Contact.getContacts()))
                let selectionModes: [ListViewSelectionMode] = [.none, .single, .multiple, .extended]
                selectionModeBox.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as? ComboBox)?.selectedIndex ?? 0)
                    listView.selectionMode = selectionModes[index]
                }
            })
    }

    private static func dragDrop() -> ControlExample {
        ControlExample(
            header: tr("ListViews with Drag, Drop, and Reordering Support"),
            xaml: """
                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                """ + "\n" + contactTemplate + "\n" + """
                        </StackPanel.Resources>
                        <Grid>
                            <Grid.RowDefinitions>
                                <RowDefinition Height="Auto"/>
                                <RowDefinition Height="Auto"/>
                            </Grid.RowDefinitions>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="1*"/>
                                <ColumnDefinition Width="1*"/>
                            </Grid.ColumnDefinitions>
                            <TextBlock Style="{StaticResource BodyTextBlockStyle}">
                                In these ListView controls, you can drag and drop within a list to reorder items, or drag and drop between lists to move items.
                            </TextBlock>
                            <ListView
                                Name="DragDropListView"
                                Grid.Row="1"
                                Grid.Column="0"
                                Height="400"
                                MinWidth="350"
                                Margin="12"
                                AllowDrop="True"
                                BorderBrush="{ThemeResource ControlStrongStrokeColorDefaultBrush}"
                                BorderThickness="1"
                                CanDragItems="True"
                                CanReorderItems="True"
                                ItemTemplate="{StaticResource ContactListViewTemplate}"
                                SelectionMode="Single"/>
                            <ListView
                                Name="DragDropListView2"
                                Grid.Row="1"
                                Grid.Column="1"
                                Height="400"
                                MinWidth="350"
                                AllowDrop="True"
                                BorderBrush="{ThemeResource ControlStrongStrokeColorDefaultBrush}"
                                BorderThickness="1"
                                CanDragItems="True"
                                CanReorderItems="True"
                                ItemTemplate="{StaticResource ContactListViewTemplate}"
                                SelectionMode="Single"/>
                        </Grid>
                    </StackPanel>
                    """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let source = try root.findName("DragDropListView") as! ListView
                let target = try root.findName("DragDropListView2") as! ListView
                let contacts1 = observableItems(Contact.getContacts())
                let contacts2 = observableItems([
                    Contact("John", "Doe", "ABC Printers"),
                    Contact("Jane", "Doe", "XYZ Refrigerators"),
                    Contact("Santa", "Claus", "North Pole Toy Factory Inc."),
                ])
                source.showContacts(contacts1)
                target.showContacts(contacts2)

                // The dragged contacts travel in the data package; both lists take drops from each other
                for (list, contacts, _, otherContacts) in [
                    (source, contacts1, target, contacts2), (target, contacts2, source, contacts1),
                ] {
                    list.dragItemsStarting.addHandler { _, args in
                        guard let args, let data = args.data else { return }
                        let moving = (0..<args.items.count).compactMap { args.items.getAt(UInt32($0)) as? Contact }
                        _ = data.properties.insert("contacts", moving)
                        data.requestedOperation = .move
                    }
                    list.dragOver.addHandler { _, args in args?.acceptedOperation = .move }
                    list.drop.addHandler { sender, args in
                        guard let list = sender as? ListView else { return }
                        drop(args, on: list, contacts: contacts, other: otherContacts)
                    }
                }
                target.dragEnter.addHandler { _, args in args?.dragUIOverride?.isGlyphVisible = false }
                """,
            wire: { root in
                let source = try root.findName("DragDropListView") as! ListView
                let target = try root.findName("DragDropListView2") as! ListView
                let contacts1 = observableItems(Contact.getContacts())
                let contacts2 = observableItems([
                    Contact("John", "Doe", "ABC Printers"),
                    Contact("Jane", "Doe", "XYZ Refrigerators"),
                    Contact("Santa", "Claus", "North Pole Toy Factory Inc."),
                ])
                source.showContacts(contacts1)
                target.showContacts(contacts2)
                for (list, contacts, _, otherContacts) in [
                    (source, contacts1, target, contacts2), (target, contacts2, source, contacts1),
                ] {
                    list.dragItemsStarting.addHandler { _, args in
                        guard let args, let data = args.data else { return }
                        let moving = (0..<args.items.count).compactMap { args.items.getAt(UInt32($0)) as? Contact }
                        _ = data.properties.insert("contacts", moving)
                        data.requestedOperation = .move
                    }
                    list.dragOver.addHandler { _, args in args?.acceptedOperation = .move }
                    list.drop.addHandler { sender, args in
                        guard let list = sender as? ListView else { return }
                        drop(args, on: list, contacts: contacts, other: otherContacts)
                    }
                }
                target.dragEnter.addHandler { _, args in args?.dragUIOverride?.isGlyphVisible = false }
            })
    }

    /// 把拖动的联系人插到落点处，再从另一个列表删掉。插入序号按首项的高度估算：落在某项的下半格就插到它后面。
    private static func drop(_ args: DragEventArgs?, on list: ListView, contacts: WinUI.IVectorAny?, other: WinUI.IVectorAny?) {
        guard let args, let deferral = try? args.getDeferral(), let contacts,
            let moving = args.dataView.properties.lookup("contacts") as? [Contact]
        else { return }
        let count = Int((try? contacts.get_Size()) ?? 0)
        var index = 0
        if count != 0, let position = try? args.getPosition(list.itemsPanelRoot),
            let first = try? list.containerFromIndex(0) as? ListViewItem
        {
            let itemHeight = first.actualHeight + first.margin.top + first.margin.bottom
            index = min(count - 1, Int(Double(position.y) / itemHeight))
            if let target = try? list.containerFromIndex(Int32(index)) as? ListViewItem,
                let inTarget = try? args.getPosition(target), Double(inTarget.y) > itemHeight / 2
            {
                index += 1
            }
            index = min(count, index)
        }
        for contact in moving {
            try? contacts.InsertAt(UInt32(index), contact)
            if let other, let at = other.objects(as: Contact.self).firstIndex(where: { $0 === contact }) {
                try? other.RemoveAt(UInt32(at))
            }
        }
        args.acceptedOperation = .move
        try? deferral.complete()
    }

    /// 选项栏是 Sticky Headers 开关。
    private static func groupedHeaders() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: stickyOptionsXAML)
        return ControlExample(
            header: tr("ListView with Grouped Headers"),
            xaml: """
                <!-- ListViews with grouped items must be bound to a CollectionViewSource, as shown below.
                This CollectionViewSource is defined in the XAML below, but is bound to an ItemsSource in the
                code below. See the code below for more details on how to create/bind to a grouped list. -->

                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                """ + "\n" + contactTemplate + "\n" + """
                            <CollectionViewSource x:Key="ContactsCVS" IsSourceGrouped="True"/>
                        </StackPanel.Resources>
                        <TextBlock Margin="0,0,0,15" TextWrapping="Wrap">
                            Switch the toggle on the right to enable sticky group headers, which makes the headers stay put at the top of the ListView while scrolling.
                        </TextBlock>
                        <ListView
                            Name="GroupedListView"
                            Width="400"
                            Height="400"
                            HorizontalAlignment="Left"
                            BorderBrush="{ThemeResource ControlStrongStrokeColorDefaultBrush}"
                            BorderThickness="1"
                            ItemTemplate="{StaticResource ContactListViewTemplate}"
                            SelectionMode="Single"
                            ShowsScrollingPlaceholders="True">
                            <ListView.ItemsPanel>
                                <ItemsPanelTemplate>
                                    <ItemsStackPanel AreStickyGroupHeadersEnabled="False"/>
                                </ItemsPanelTemplate>
                            </ListView.ItemsPanel>
                            <ListView.GroupStyle>
                                <GroupStyle>
                                    <GroupStyle.HeaderTemplate>
                                        <DataTemplate>
                                            <Border AutomationProperties.AccessibilityView="Raw">
                                            <TextBlock
                                                Name="Key"
                                                Style="{ThemeResource TitleTextBlockStyle}"
                                                AutomationProperties.AccessibilityView="Raw"/>
                                            </Border>
                                        </DataTemplate>
                                    </GroupStyle.HeaderTemplate>
                                </GroupStyle>
                            </ListView.GroupStyle>
                        </ListView>
                    </StackPanel>
                    """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let listView = try root.findName("GroupedListView") as! ListView
                let contacts: CollectionViewSource = root.resources.lookup("ContactsCVS") as! CollectionViewSource
                let stickySwitch: ToggleSwitch = options.requireElement("StickySwitch")

                // Sample data: Models/SampleData.swift
                contacts.source = items(Contact.getContactsGrouped())
                listView.itemsSource = contacts.view
                listView.prepareContainers { item, root in
                    guard let contact = item as? Contact else { return }
                    fill(contact, in: root)
                }

                // Group headers don't raise ContainerContentChanging. A new container is filled when it is loaded; a
                // recycled one keeps its template and is not loaded again, so it is filled here, for the group it is reused.
                listView.choosingGroupHeaderContainer.addHandler { _, args in
                    let header = args?.groupHeaderContainer ?? ListViewHeaderItem()
                    args?.groupHeaderContainer = header
                    if let key = (args?.group as? GroupInfoList)?.key {
                        (header.contentTemplateRoot as? FrameworkElement)?.textBlock("Key").text = key
                    }
                    header.whenFirstPrepared {
                        header.loaded.addHandler { sender, _ in
                            guard let header = sender as? ListViewBaseHeaderItem,
                                let group = header.content as? GroupInfoList,
                                let root = header.contentTemplateRoot as? FrameworkElement
                            else { return }
                            root.textBlock("Key").text = group.key
                        }
                    }
                }
                stickySwitch.toggled.addHandler { sender, _ in
                    let sticky = (sender as? ToggleSwitch)?.isOn ?? false
                    (listView.itemsPanelRoot as? ItemsStackPanel)?.areStickyGroupHeadersEnabled = sticky
                }
                """,
            options: options,
            wire: { root in
                let listView = try root.findName("GroupedListView") as! ListView
                let contacts: CollectionViewSource = root.resources.lookup("ContactsCVS") as! CollectionViewSource
                let stickySwitch: ToggleSwitch = options.requireElement("StickySwitch")
                contacts.source = items(Contact.getContactsGrouped())
                listView.itemsSource = contacts.view
                listView.prepareContainers { item, root in
                    guard let contact = item as? Contact else { return }
                    fill(contact, in: root)
                }
                // 组头不触发 ContainerContentChanging。新容器在 Loaded 时填；回收复用的容器保留着模板、不会再次 Loaded，
                // 所以在这里按它即将显示的分组直接改文字。
                listView.choosingGroupHeaderContainer.addHandler { _, args in
                    let header = args?.groupHeaderContainer ?? ListViewHeaderItem()
                    args?.groupHeaderContainer = header
                    if let key = (args?.group as? GroupInfoList)?.key {
                        (header.contentTemplateRoot as? FrameworkElement)?.textBlock("Key").text = key
                    }
                    header.whenFirstPrepared {
                        header.loaded.addHandler { sender, _ in
                            guard let header = sender as? ListViewBaseHeaderItem,
                                let group = header.content as? GroupInfoList,
                                let root = header.contentTemplateRoot as? FrameworkElement
                            else { return }
                            root.textBlock("Key").text = group.key
                        }
                    }
                }
                stickySwitch.toggled.addHandler { sender, _ in
                    let sticky = (sender as? ToggleSwitch)?.isOn ?? false
                    (listView.itemsPanelRoot as? ItemsStackPanel)?.areStickyGroupHeadersEnabled = sticky
                }
            })
    }

    /// 选项栏是三个筛选框。
    private static func filtering() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: filterOptionsXAML)
        return ControlExample(
            header: tr("ListView with filtering"),
            xaml: """
                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                """ + "\n" + contactTemplate + "\n" + """
                        </StackPanel.Resources>
                        <ListView
                            Name="FilteredListView"
                            Width="400"
                            Height="400"
                            BorderBrush="{ThemeResource ControlStrongStrokeColorDefaultBrush}"
                            BorderThickness="1"
                            ItemTemplate="{StaticResource ContactListViewTemplate}"
                            SelectionMode="Single"
                            ShowsScrollingPlaceholders="True"/>
                    </StackPanel>
                    """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let listView = try root.findName("FilteredListView") as! ListView
                let firstName: TextBox = options.requireElement("FilterByFirstName")
                let lastName: TextBox = options.requireElement("FilterByLastName")
                let company: TextBox = options.requireElement("FilterByCompany")

                let contacts = Contact.getContacts()
                let shown = observableItems(contacts)
                listView.showContacts(shown)

                // A contact must match all three filters
                let matches: (Contact) -> Bool = { contact in
                    [(firstName, contact.firstName), (lastName, contact.lastName), (company, contact.company)]
                        // An empty filter matches everything: range(of: "") is nil in Foundation on Windows
                        .allSatisfy { box, value in box.text.isEmpty || value.range(of: box.text, options: .caseInsensitive) != nil }
                }
                for box in [firstName, lastName, company] {
                    box.textChanged.addHandler { _, _ in
                        let matching = contacts.filter(matches)
                        // Remove the contacts that no longer match, then add back the ones that do
                        for (index, contact) in shown.objects(as: Contact.self).enumerated().reversed()
                        where !matching.contains(where: { $0 === contact }) {
                            try? shown.RemoveAt(UInt32(index))
                        }
                        for contact in matching where !shown.objects(as: Contact.self).contains(where: { $0 === contact }) {
                            try? shown.Append(contact)
                        }
                    }
                }
                """,
            options: options,
            wire: { root in
                let listView = try root.findName("FilteredListView") as! ListView
                let firstName: TextBox = options.requireElement("FilterByFirstName")
                let lastName: TextBox = options.requireElement("FilterByLastName")
                let company: TextBox = options.requireElement("FilterByCompany")
                let contacts = Contact.getContacts()
                let shown = observableItems(contacts)
                listView.showContacts(shown)
                let matches: (Contact) -> Bool = { contact in
                    [(firstName, contact.firstName), (lastName, contact.lastName), (company, contact.company)]
                        // An empty filter matches everything: range(of: "") is nil in Foundation on Windows
                        .allSatisfy { box, value in box.text.isEmpty || value.range(of: box.text, options: .caseInsensitive) != nil }
                }
                for box in [firstName, lastName, company] {
                    box.textChanged.addHandler { _, _ in
                        let matching = contacts.filter(matches)
                        for (index, contact) in shown.objects(as: Contact.self).enumerated().reversed()
                        where !matching.contains(where: { $0 === contact }) {
                            try? shown.RemoveAt(UInt32(index))
                        }
                        for contact in matching where !shown.objects(as: Contact.self).contains(where: { $0 === contact }) {
                            try? shown.Append(contact)
                        }
                    }
                }
            })
    }

    /// 选项栏是 Send Message / Receive Message 两个按钮。
    private static func messaging() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: messageOptionsXAML)
        return ControlExample(
            header: tr("ListView for Messaging or Data Logging"),
            xaml: """
                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <TextBlock Margin="0,0,0,15" TextWrapping="Wrap">
                        This ListView is inverted to grow from the bottom up. It's a good way to display logs or messages, with most recent at the bottom.
                    </TextBlock>
                    <ListView
                        Name="InvertedListView"
                        Height="400"
                        BorderBrush="{ThemeResource ControlStrongStrokeColorDefaultBrush}"
                        BorderThickness="1"
                        SelectionMode="None">
                        <ListView.ItemsPanel>
                            <ItemsPanelTemplate>
                                <ItemsStackPanel VerticalAlignment="Bottom" ItemsUpdatingScrollMode="KeepLastItemInView"/>
                            </ItemsPanelTemplate>
                        </ListView.ItemsPanel>
                        <ListView.ItemContainerStyle>
                            <Style TargetType="ListViewItem">
                                <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
                            </Style>
                        </ListView.ItemContainerStyle>
                        <ListView.ItemTemplate>
                            <DataTemplate>
                                <Grid Name="Bubble" Height="Auto" Margin="4">
                                    <StackPanel
                                        MinHeight="75"
                                        Width="350"
                                        Padding="10,0,0,10"
                                        Background="{ThemeResource SystemColorHighlightColor}"
                                        CornerRadius="{StaticResource ControlCornerRadius}">
                                        <TextBlock
                                            Name="Text"
                                            Padding="0,10,0,0"
                                            FontSize="20"
                                            Foreground="{ThemeResource SystemColorHighlightTextColor}"/>
                                        <TextBlock
                                            Name="Date"
                                            Padding="0,0,0,10"
                                            FontSize="15"
                                            Foreground="{ThemeResource SystemColorHighlightTextColor}"/>
                                    </StackPanel>
                                </Grid>
                            </DataTemplate>
                        </ListView.ItemTemplate>
                    </ListView>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let listView = try root.findName("InvertedListView") as! ListView
                let sendButton: Button = options.requireElement("SendMessageButton")
                let receiveButton: Button = options.requireElement("ReceiveMessageButton")

                // Sample data: Models/SampleData.swift. Sent messages hug the right edge, received ones the left
                var number = 0
                let messages = single_threaded_observable_vector([])
                listView.itemsSource = messages
                listView.prepareContainers { item, root in
                    guard let message = item as? Message else { return }
                    root.textBlock("Text").text = message.text
                    root.textBlock("Date").text = message.date.formatted(date: .numeric, time: .standard)
                    (try? root.findName("Bubble") as? Grid)?.horizontalAlignment = message.alignment
                }
                let add = { (sent: Bool) in
                    number += 1
                    try? messages?.Append(Message(number, sent: sent))
                }
                add(true)
                sendButton.click.addHandler { _, _ in add(true) }
                receiveButton.click.addHandler { _, _ in add(false) }
                """,
            options: options,
            wire: { root in
                let listView = try root.findName("InvertedListView") as! ListView
                let sendButton: Button = options.requireElement("SendMessageButton")
                let receiveButton: Button = options.requireElement("ReceiveMessageButton")
                var number = 0
                let messages = single_threaded_observable_vector([])
                listView.itemsSource = messages
                listView.prepareContainers { item, root in
                    guard let message = item as? Message else { return }
                    root.textBlock("Text").text = message.text
                    root.textBlock("Date").text = message.date.formatted(date: .numeric, time: .standard)
                    (try? root.findName("Bubble") as? Grid)?.horizontalAlignment = message.alignment
                }
                let add = { (sent: Bool) in
                    number += 1
                    try? messages?.Append(Message(number, sent: sent))
                }
                add(true)
                sendButton.click.addHandler { _, _ in add(true) }
                receiveButton.click.addHandler { _, _ in add(false) }
            })
    }

    private static func images() -> ControlExample {
        ControlExample(
            header: tr("ListView with Images"),
            xaml: """
                <ListView
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                    Name="Control4"
                    Height="400"
                    MinWidth="550"
                    AllowDrop="True"
                    BorderBrush="{ThemeResource ControlStrongStrokeColorDefaultBrush}"
                    BorderThickness="1"
                    CanDrag="True"
                    CanDragItems="True"
                    CanReorderItems="True">
                    <ListView.ItemTemplate>
                        <DataTemplate>
                            <Grid Name="Entry" Margin="0,12,0,12">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="Auto" MinWidth="150"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>
                                <Image Name="Image" MaxHeight="100" Stretch="Fill"/>
                                <StackPanel Grid.Column="1" Margin="12,0,0,0">
                                    <TextBlock
                                        Name="Title"
                                        Margin="0,0,0,6"
                                        HorizontalAlignment="Left"
                                        FontSize="14"
                                        FontWeight="SemiBold"
                                        LineHeight="20"
                                        Style="{ThemeResource BaseTextBlockStyle}"/>
                                    <TextBlock
                                        Name="Description"
                                        Width="350"
                                        MaxHeight="60"
                                        Margin="0,0,0,10"
                                        FontFamily="Segoe UI"
                                        FontWeight="Normal"
                                        Style="{ThemeResource BodyTextBlockStyle}"
                                        TextTrimming="CharacterEllipsis"
                                        TextWrapping="Wrap"/>
                                    <StackPanel Orientation="Horizontal">
                                        <TextBlock Name="Views" Style="{ThemeResource CaptionTextBlockStyle}"/>
                                        <TextBlock Style="{ThemeResource CaptionTextBlockStyle}" Text=" Views "/>
                                        <TextBlock Style="{ThemeResource CaptionTextBlockStyle}" Text=" &#x22C5; "/>
                                        <TextBlock Name="Likes" Margin="5,0,0,0" Style="{ThemeResource CaptionTextBlockStyle}"/>
                                        <TextBlock Style="{ThemeResource CaptionTextBlockStyle}" Text=" Likes"/>
                                    </StackPanel>
                                </StackPanel>
                            </Grid>
                        </DataTemplate>
                    </ListView.ItemTemplate>
                </ListView>
                """,
            swift: """
                let listView = try XamlReader.load(xaml) as! ListView

                // Sample data: Models/SampleData.swift. Reordering by drag moves the items in the source itself, which a
                // plain items(...) is not
                listView.itemsSource = observableItems(CustomDataObject.getDataObjects())
                listView.prepareContainers { item, root in
                    guard let item = item as? CustomDataObject else { return }
                    fill(item, in: root)
                    if let entry = try? root.findName("Entry") as? Grid {
                        try? AutomationProperties.setName(entry, item.title)
                    }
                    // A trimmed description shows its full text in a tooltip
                    let description = root.textBlock("Description")
                    description.whenFirstPrepared {
                        description.isTextTrimmedChanged.addHandler { sender, _ in
                            guard let description = sender else { return }
                            try? ToolTipService.setToolTip(description, description.isTextTrimmed ? description.text : "")
                        }
                    }
                }
                """,
            wire: { root in
                let listView = root as! ListView
                listView.itemsSource = observableItems(CustomDataObject.getDataObjects())
                listView.prepareContainers { item, root in
                    guard let item = item as? CustomDataObject else { return }
                    fill(item, in: root)
                    if let entry = try? root.findName("Entry") as? Grid {
                        try? AutomationProperties.setName(entry, item.title)
                    }
                    let description = root.textBlock("Description")
                    description.whenFirstPrepared {
                        description.isTextTrimmedChanged.addHandler { sender, _ in
                            guard let description = sender else { return }
                            try? ToolTipService.setToolTip(description, description.isTextTrimmed ? description.text : "")
                        }
                    }
                }
            })
    }

    private static func contextMenus() -> ControlExample {
        ControlExample(
            header: tr("ListView with context menus"),
            xaml: """
                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                        <DataTemplate x:Key="ContactContextMenuTemplate">
                            <Grid Name="Entry">
                                <Grid.ContextFlyout>
                                    <MenuFlyout>
                                        <MenuFlyoutItem Name="DeleteItem" Text="Delete"/>
                                    </MenuFlyout>
                                </Grid.ContextFlyout>
                                <Grid.RowDefinitions>
                                    <RowDefinition Height="*"/>
                                    <RowDefinition Height="*"/>
                                </Grid.RowDefinitions>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="Auto"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>
                                <Ellipse
                                    Grid.RowSpan="2"
                                    Width="32"
                                    Height="32"
                                    Margin="6"
                                    HorizontalAlignment="Center"
                                    VerticalAlignment="Center"
                                    Fill="{ThemeResource ControlStrongFillColorDefaultBrush}"/>
                                <TextBlock
                                    Name="Name"
                                    Grid.Column="1"
                                    Margin="12,6,0,0"
                                    Style="{ThemeResource BaseTextBlockStyle}"/>
                                <TextBlock
                                    Name="Company"
                                    Grid.Row="1"
                                    Grid.Column="1"
                                    Margin="12,0,0,6"
                                    Style="{ThemeResource BodyTextBlockStyle}"/>
                            </Grid>
                        </DataTemplate>
                    </StackPanel.Resources>
                    <TextBlock Margin="0,0,0,15" TextWrapping="Wrap">
                        This ListView allows users to right click to open a context menu. In this case, the context menu provides the option to delete an entry.
                    </TextBlock>
                    <ListView
                        Name="ContextMenuList"
                        Width="400"
                        Height="400"
                        HorizontalAlignment="Left"
                        BorderThickness="1"
                        ItemTemplate="{StaticResource ContactContextMenuTemplate}"
                        SelectionMode="Single"
                        ShowsScrollingPlaceholders="True"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let listView = try root.findName("ContextMenuList") as! ListView

                let contacts = observableItems(Contact.getContacts())
                listView.showContacts(contacts)
                listView.prepareContainers { item, root in
                    guard let contact = item as? Contact, let entry = try? root.findName("Entry") as? Grid,
                        let menu = entry.contextFlyout as? MenuFlyout, let deleteItem = menu.items.getAt(0) as? MenuFlyoutItem
                    else { return }
                    // The container is recycled for other contacts: the handler reads the contact from the item, not from the closure
                    deleteItem.whenFirstPrepared {
                        deleteItem.click.addHandler { sender, _ in
                            guard let contact = (sender as? MenuFlyoutItem)?.dataContext as? Contact else { return }
                            if let index = contacts.objects(as: Contact.self).firstIndex(where: { $0 === contact }) {
                                try? contacts.RemoveAt(UInt32(index))
                            }
                        }
                    }
                    deleteItem.dataContext = contact
                }
                """,
            wire: { root in
                let listView = try root.findName("ContextMenuList") as! ListView
                let contacts = observableItems(Contact.getContacts())
                listView.showContacts(contacts)
                listView.prepareContainers { item, root in
                    guard let contact = item as? Contact, let entry = try? root.findName("Entry") as? Grid,
                        let menu = entry.contextFlyout as? MenuFlyout, let deleteItem = menu.items.getAt(0) as? MenuFlyoutItem
                    else { return }
                    // The container is recycled for other contacts: the handler reads the contact from the item, not from the closure
                    deleteItem.whenFirstPrepared {
                        deleteItem.click.addHandler { sender, _ in
                            guard let contact = (sender as? MenuFlyoutItem)?.dataContext as? Contact else { return }
                            if let index = contacts.objects(as: Contact.self).firstIndex(where: { $0 === contact }) {
                                try? contacts.RemoveAt(UInt32(index))
                            }
                        }
                    }
                    deleteItem.dataContext = contact
                }
            })
    }

    /// 选项栏是 Save position / Restore position 两个按钮。
    private static func restoreScrollPosition() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: positionOptionsXAML)
        return ControlExample(
            header: tr("Save and restore the scroll position using ListViewPersistenceHelper."),
            xaml: namesListXAML("RestoreScrollListView"),
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let listView = try root.findName("RestoreScrollListView") as! ListView
                let saveButton: Button = options.requireElement("SavePositionButton")
                let restoreButton: Button = options.requireElement("RestorePositionButton")

                // Each line is prefixed with its index so the position in the list is easy to track
                let names = Contact.getContacts().enumerated().map { "\\($0.offset + 1). \\($0.element.name)" }
                let source = showNames(listView, names)!

                // In a real app, keep the position somewhere that outlives the page
                var savedPosition = ""
                let itemToKey: ListViewItemToKeyHandler = { boxedString($0) ?? "" }
                saveButton.click.addHandler { _, _ in
                    if let position = try? ListViewPersistenceHelper.getRelativeScrollPosition(listView, itemToKey) {
                        savedPosition = position
                    }
                    restoreButton.isEnabled = true
                }
                restoreButton.click.addHandler { _, _ in
                    guard !savedPosition.isEmpty else { return }
                    // Upstream returns Task.FromResult(…) with the item for the key. Take the item from the source
                    // vector itself: XAML matches items by identity, and boxing the string again makes a new object.
                    _ = try? ListViewPersistenceHelper.setRelativeScrollPositionAsync(listView, savedPosition) { key in
                        guard let index = names.firstIndex(of: key) else { return nil }
                        return CompletedOperation(try source.GetAt(UInt32(index)))
                    }
                }
                """,
            options: options,
            wire: { root in
                let listView = try root.findName("RestoreScrollListView") as! ListView
                let saveButton: Button = options.requireElement("SavePositionButton")
                let restoreButton: Button = options.requireElement("RestorePositionButton")

                // Each line is prefixed with its index so the position in the list is easy to track
                let names = Contact.getContacts().enumerated().map { "\($0.offset + 1). \($0.element.name)" }
                let source = showNames(listView, names)!

                // In a real app, keep the position somewhere that outlives the page
                var savedPosition = ""
                let itemToKey: ListViewItemToKeyHandler = { boxedString($0) ?? "" }
                saveButton.click.addHandler { _, _ in
                    if let position = try? ListViewPersistenceHelper.getRelativeScrollPosition(listView, itemToKey) {
                        savedPosition = position
                    }
                    restoreButton.isEnabled = true
                }
                restoreButton.click.addHandler { _, _ in
                    guard !savedPosition.isEmpty else { return }
                    // Upstream returns Task.FromResult(…) with the item for the key. Take the item from the source
                    // vector itself: XAML matches items by identity, and boxing the string again makes a new object.
                    _ = try? ListViewPersistenceHelper.setRelativeScrollPositionAsync(listView, savedPosition) { key in
                        guard let index = names.firstIndex(of: key) else { return nil }
                        return CompletedOperation(try source.GetAt(UInt32(index)))
                    }
                }
            })
    }

    /// 选项栏是序号 NumberBox、对齐方式 ComboBox 和 Scroll into view 按钮。
    private static func scrollIntoView() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: scrollOptionsXAML)
        return ControlExample(
            header: tr("Scroll a ListView programmatically with ScrollIntoView."),
            xaml: namesListXAML("ScrollIntoViewListView"),
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let listView = try root.findName("ScrollIntoViewListView") as! ListView
                let indexBox: NumberBox = options.requireElement("ScrollIndexNumberBox")
                let alignmentBox: ComboBox = options.requireElement("ScrollAlignmentComboBox")
                let scrollButton: Button = options.requireElement("ScrollIntoViewButton")

                // Ten copies of the contact list, so there is something to scroll to
                let names = Contact.getContacts().map(\\.name)
                showNames(listView, (1...(names.count * 10)).map { "\\($0). \\(names[($0 - 1) % names.count])" })

                scrollButton.click.addHandler { _, _ in
                    // 清空的 NumberBox 报告 NaN，Int(NaN) 会陷阱；NaN 的比较恒为假，先按范围筛掉再转换。
                    guard (0..<Double(listView.items.count)).contains(indexBox.value) else { return }
                    let index = Int(indexBox.value)
                    let alignment: ScrollIntoViewAlignment = alignmentBox.selectedIndex == 1 ? .leading : .default
                    try? listView.scrollIntoView(listView.items.getAt(UInt32(index)), alignment)
                }
                """,
            options: options,
            wire: { root in
                let listView = try root.findName("ScrollIntoViewListView") as! ListView
                let indexBox: NumberBox = options.requireElement("ScrollIndexNumberBox")
                let alignmentBox: ComboBox = options.requireElement("ScrollAlignmentComboBox")
                let scrollButton: Button = options.requireElement("ScrollIntoViewButton")
                let names = Contact.getContacts().map(\.name)
                showNames(listView, (1...(names.count * 10)).map { "\($0). \(names[($0 - 1) % names.count])" })
                scrollButton.click.addHandler { _, _ in
                    // 清空的 NumberBox 报告 NaN，Int(NaN) 会陷阱；NaN 的比较恒为假，先按范围筛掉再转换。
                    guard (0..<Double(listView.items.count)).contains(indexBox.value) else { return }
                    let index = Int(indexBox.value)
                    let alignment: ScrollIntoViewAlignment = alignmentBox.selectedIndex == 1 ? .leading : .default
                    try? listView.scrollIntoView(listView.items.getAt(UInt32(index)), alignment)
                }
            })
    }

    /// 只有一行文字的名单：每行前面带上序号。
    private static func namesListXAML(_ name: String) -> String {
        """
        <StackPanel
            xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
            xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
            <StackPanel.Resources>
                <DataTemplate x:Key="NameTemplate">
                    <TextBlock Name="Text" Margin="0,8,0,8"/>
                </DataTemplate>
            </StackPanel.Resources>
            <ListView
                    Name="\(name)"
                Width="400"
                Height="220"
                HorizontalAlignment="Left"
                BorderBrush="{ThemeResource ControlStrongStrokeColorDefaultBrush}"
                BorderThickness="1"
                ItemTemplate="{StaticResource NameTemplate}"/>
        </StackPanel>
        """
    }

    /// 字符串名单做数据源；字符串条目经 boxedString 取回后填进模板。返回数据源向量。
    @discardableResult
    private static func showNames(_ listView: ListView, _ names: [String]) -> WinUI.IVectorAny? {
        let source: WinUI.IVectorAny? = try? single_threaded_vector_inspectable(names)?.QueryInterface()
        listView.itemsSource = source
        listView.prepareContainers { item, root in
            guard let name = boxedString(item) else { return }
            root.textBlock("Text").text = name
        }
        return source
    }

    /// 几个示例共用的联系人模板（头像圆点、姓名、公司）。缩进按它在示例 XAML 里的位置写，拼进字面量后不用再调。
    private static let contactTemplate = """
                <DataTemplate x:Key="ContactListViewTemplate">
                    <Grid>
                        <Grid.RowDefinitions>
                            <RowDefinition Height="*"/>
                            <RowDefinition Height="*"/>
                        </Grid.RowDefinitions>
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="Auto"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>
                        <Ellipse
                            Grid.RowSpan="2"
                            Width="32"
                            Height="32"
                            Margin="6"
                            HorizontalAlignment="Center"
                            VerticalAlignment="Center"
                            Fill="{ThemeResource ControlStrongFillColorDefaultBrush}"/>
                        <TextBlock
                            Name="Name"
                            Grid.Column="1"
                            Margin="12,6,0,0"
                            Style="{ThemeResource BaseTextBlockStyle}"/>
                        <TextBlock
                            Name="Company"
                            Grid.Row="1"
                            Grid.Column="1"
                            Margin="12,0,0,6"
                            Style="{ThemeResource BodyTextBlockStyle}"/>
                    </Grid>
                </DataTemplate>
        """

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let selectionOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
            <ComboBox Name="SelectionModeBox" Margin="0,12,0,0" Header="SelectionMode" SelectedIndex="1">
                <x:String>None</x:String>
                <x:String>Single</x:String>
                <x:String>Multiple</x:String>
                <x:String>Extended</x:String>
            </ComboBox>
        </StackPanel>
        """

    private static let filterOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                    Width="200">
            <TextBlock Margin="8,8,8,4" Style="{ThemeResource BaseTextBlockStyle}">Filter by...</TextBlock>
            <TextBox Name="FilterByFirstName" Margin="8" HorizontalAlignment="Stretch" Header="First name"/>
            <TextBox Name="FilterByLastName" Margin="8" HorizontalAlignment="Stretch" Header="Last name"/>
            <TextBox Name="FilterByCompany" Margin="8" HorizontalAlignment="Stretch" Header="Company"/>
        </StackPanel>
        """

    private static let messageOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                    HorizontalAlignment="Right">
            <Button Name="SendMessageButton" Margin="0,0,0,10" Content="Send Message"/>
            <Button Name="ReceiveMessageButton" Content="Receive Message"/>
        </StackPanel>
        """

    private static let stickyOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
            <ToggleSwitch Name="StickySwitch" Header="Sticky Headers" IsOn="False"/>
        </StackPanel>
        """

    private static let positionOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                    Spacing="8">
            <Button Name="SavePositionButton" Content="Save position"/>
            <Button Name="RestorePositionButton" Content="Restore position" IsEnabled="False"/>
        </StackPanel>
        """

    private static let scrollOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                    Spacing="8">
            <NumberBox
                Name="ScrollIndexNumberBox"
                Header="Index"
                LargeChange="10"
                Maximum="999"
                Minimum="0"
                SmallChange="1"
                SpinButtonPlacementMode="Inline"
                ValidationMode="InvalidInputOverwritten"
                Value="10"/>
            <ComboBox Name="ScrollAlignmentComboBox" Header="Alignment" SelectedIndex="0">
                <ComboBoxItem Content="Default"/>
                <ComboBoxItem Content="Leading"/>
            </ComboBox>
            <Button Name="ScrollIntoViewButton" Content="Scroll into view"/>
        </StackPanel>
        """
}
