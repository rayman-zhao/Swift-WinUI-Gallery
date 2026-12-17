import ControlsModule
import Foundation
import RsUI
import WinUI
import WindowsFoundation

/// 本库自己的说明页，上游没有对应页面：控件与 Swift 之间条目和值是怎么来回传递的。
enum ItemsAndValuesSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("Give a control a read-only list"),
                prose: localized(
                    """
                    <StackPanel MaxWidth="1064" HorizontalAlignment="Left" Spacing="12">
                        <RichTextBlock>
                            <Paragraph>{x:Tr ItemsSource accepts anything that can be enumerated the WinRT way. A Swift class can implement IBindableIterable itself; items(…) returns one that holds your objects. The control enumerates it once and keeps what it read. A plain Swift array is not accepted.}</Paragraph>
                            <Paragraph>{x:Tr The items that come back from events are the objects you passed in. Because the control keeps its own copy, changing your array afterwards shows nothing: assign a new source instead.}</Paragraph>
                            <Paragraph>{x:Tr items(…), observableItems(…), boxedString(…) and boxedInt32(…) on this page are small helpers from this gallery's SampleSupport.swift; what they call comes from the swift-cppwinrt package.}</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """),
                xaml: """
                    <StackPanel Spacing="8">
                        <ListView Name="List" Height="216" Width="240" HorizontalAlignment="Left"/>
                        <Button Name="Reverse" Content="Reverse order" HorizontalAlignment="Left"/>
                    </StackPanel>
                    """,
                swift: """
                    let list = try root.findName("List") as! ListView
                    var fruits = ["Apple", "Banana", "Cherry", "Dates", "Elderberry"]

                    list.itemsSource = items(fruits)

                    // The control keeps a copy of its own: it cannot see a later change to the array.
                    fruits.reverse()
                    list.itemsSource = items(fruits)
                    """,
                wire: { root in
                    let list = try root.findName("List") as! ListView
                    var fruits = ["Apple", "Banana", "Cherry", "Dates", "Elderberry"]
                    list.itemsSource = items(fruits)
                    let reverse = try root.findName("Reverse") as! Button
                    reverse.click.addHandler { _, _ in
                        fruits.reverse()
                        list.itemsSource = items(fruits)
                    }
                }),
            ControlExample(
                header: tr("Change the list while it is displayed"),
                prose: localized(
                    """
                    <StackPanel MaxWidth="1064" HorizontalAlignment="Left" Spacing="12">
                        <RichTextBlock>
                            <Paragraph>{x:Tr For a list that changes, use the observable vector that observableItems(…) creates: it is the native IObservableVector that WinUI listens to, so Append, InsertAt and RemoveAt update the control at once, and drag reordering writes back into it. Do not implement the observable interfaces on a Swift class: a ListView drops its notifications, and an ItemsRepeater crashes on them.}</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """),
                xaml: """
                    <StackPanel Spacing="8">
                        <ListView Name="List" Height="280" Width="240" HorizontalAlignment="Left"/>
                        <StackPanel Orientation="Horizontal" Spacing="8">
                            <Button Name="Add" Content="Add an item"/>
                            <Button Name="Remove" Content="Remove the last item"/>
                        </StackPanel>
                    </StackPanel>
                    """,
                swift: """
                    let list = try root.findName("List") as! ListView
                    let fruits = observableItems(["Apple", "Banana", "Cherry"])
                    list.itemsSource = fruits

                    try fruits.Append("Dates")                        // the ListView grows at once
                    try fruits.RemoveAt(UInt32(fruits.get_Size() - 1)) // …and shrinks
                    """,
                wire: { root in
                    let list = try root.findName("List") as! ListView
                    let fruits = observableItems(["Apple", "Banana", "Cherry"])
                    list.itemsSource = fruits
                    var added = 0
                    let add = try root.findName("Add") as! Button
                    let remove = try root.findName("Remove") as! Button
                    add.click.addHandler { _, _ in
                        added += 1
                        try? fruits.Append("Added \(added)")
                    }
                    remove.click.addHandler { _, _ in
                        if ((try? fruits.get_Size()) ?? 0) > 0 { try? fruits.RemoveAtEnd() }
                    }
                }),
            ControlExample(
                header: tr("Hand an item back with item(at:)"),
                prose: localized(
                    """
                    <StackPanel MaxWidth="1064" HorizontalAlignment="Left" Spacing="12">
                        <RichTextBlock>
                            <Paragraph>{x:Tr WinUI matches an item that you hand back against the objects the collection holds, and a Swift value that crosses into WinRT is a new object every time. Assigning a string from your array to SelectedItem therefore selects nothing, and ScrollIntoView does not move. Take the object out of the collection instead: item(at:) keeps the identity the control stored.}</Paragraph>
                            <Paragraph>{x:Tr Connected animations compare the same way.}</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """),
                xaml: """
                    <StackPanel Spacing="8">
                        <ListView Name="List" Height="168" Width="240" HorizontalAlignment="Left"/>
                        <StackPanel Orientation="Horizontal" Spacing="8">
                            <Button Name="AsValue" Content="Select Cherry as a Swift value"/>
                            <Button Name="FromVector" Content="Select Cherry with item(at:)"/>
                        </StackPanel>
                        <TextBlock Name="Selection"/>
                    </StackPanel>
                    """,
                swift: """
                    let list = try root.findName("List") as! ListView
                    let fruits = observableItems(["Apple", "Banana", "Cherry", "Dates"])
                    list.itemsSource = fruits

                    list.selectedItem = "Cherry"           // a new object as far as the control is concerned: nothing is selected
                    list.selectedItem = fruits.item(at: 2)  // the object the control stored: Cherry is selected
                    """,
                wire: { root in
                    let list = try root.findName("List") as! ListView
                    let selection = root.textBlock("Selection")
                    let fruits = observableItems(["Apple", "Banana", "Cherry", "Dates"])
                    list.itemsSource = fruits
                    let report = {
                        selection.text = tr("Selected: %@").replacingOccurrences(of: "%@", with: boxedString(list.selectedItem) ?? tr("nothing"))
                    }
                    let asValue = try root.findName("AsValue") as! Button
                    let fromVector = try root.findName("FromVector") as! Button
                    asValue.click.addHandler { _, _ in
                        list.selectedIndex = -1
                        list.selectedItem = "Cherry"
                        report()
                    }
                    fromVector.click.addHandler { _, _ in
                        list.selectedIndex = -1
                        list.selectedItem = fruits.item(at: 2)
                        report()
                    }
                }),
            ControlExample(
                header: tr("Fill a data template in code"),
                prose: localized(
                    """
                    <StackPanel MaxWidth="1064" HorizontalAlignment="Left" Spacing="12">
                        <RichTextBlock>
                            <Paragraph>{x:Tr XAML reads no property of a Swift object, so a template cannot show one. Name the elements inside the template and fill them when a container is ready: containerContentChanging on ListView and GridView, elementPrepared on ItemsRepeater. It runs again each time a container is reused.}</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """),
                xaml: """
                    <ListView Name="List" MaxWidth="400" HorizontalAlignment="Left">
                        <ListView.ItemTemplate>
                            <DataTemplate>
                                <StackPanel Margin="0,4" Spacing="2">
                                    <TextBlock Name="Name" FontWeight="SemiBold"/>
                                    <TextBlock Name="Moons" Foreground="{ThemeResource TextFillColorSecondaryBrush}"/>
                                </StackPanel>
                            </DataTemplate>
                        </ListView.ItemTemplate>
                    </ListView>
                    """,
                swift: """
                    final class Planet {
                        init(_ name: String, _ moons: Int) {
                            self.name = name
                            self.moons = moons
                        }
                        let name: String
                        let moons: Int
                    }

                    let list = try root.findName("List") as! ListView
                    list.itemsSource = items([Planet("Mercury", 0), Planet("Venus", 0), Planet("Earth", 1), Planet("Mars", 2)])

                    list.containerContentChanging.addHandler { _, args in
                        // args.item is the object that was passed in.
                        guard let args, !args.inRecycleQueue, let planet = args.item as? Planet,
                              let root = args.itemContainer?.contentTemplateRoot as? FrameworkElement
                        else { return }
                        (try? root.findName("Name") as? TextBlock)?.text = planet.name
                        (try? root.findName("Moons") as? TextBlock)?.text = "Moons: \\(planet.moons)"
                    }
                    """,
                wire: { root in
                    let list = try root.findName("List") as! ListView
                    list.itemsSource = items(
                        [Planet("Mercury", 0), Planet("Venus", 0), Planet("Earth", 1), Planet("Mars", 2)])
                    list.containerContentChanging.addHandler { _, args in
                        guard let args, !args.inRecycleQueue, let planet = args.item as? Planet,
                            let root = args.itemContainer?.contentTemplateRoot as? FrameworkElement
                        else { return }
                        (try? root.findName("Name") as? TextBlock)?.text = planet.name
                        (try? root.findName("Moons") as? TextBlock)?.text = "Moons: \(planet.moons)"
                    }
                }),
            ControlExample(
                header: tr("Read a boxed value"),
                prose: localized(
                    """
                    <StackPanel MaxWidth="1064" HorizontalAlignment="Left" Spacing="12">
                        <RichTextBlock>
                            <Paragraph>{x:Tr Properties typed Any? carry WinRT values: SelectedItem, SelectedValue, Tag, the item of a click event. To Swift each is an opaque IInspectable, so a conditional downcast such as as? String always fails. Unbox with boxedString(…) or boxedInt32(…).}</Paragraph>
                            <Paragraph>{x:Tr An Int32 and an Int are boxed as different types, IReference<Int32> and IReference<Int64>: boxedInt32 reads only the first; for an Int use boxedInt on the swift-cppwinrt shim, which accepts both. A property with a concrete type in the projection, such as TextBox.text, is a plain Swift value and needs none of this.}</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """),
                xaml: """
                    <Grid ColumnDefinitions="Auto,Auto,Auto" RowDefinitions="Auto,Auto" ColumnSpacing="16" RowSpacing="8">
                        <ComboBox Name="Fruits" Header="Strings" MinWidth="160" HorizontalAlignment="Left"/>
                        <TextBlock Name="FruitCast" Grid.Column="1" VerticalAlignment="Center" FontFamily="Consolas"/>
                        <TextBlock Name="FruitUnboxed" Grid.Column="2" VerticalAlignment="Center" FontFamily="Consolas"/>
                        <ComboBox Name="Counts" Grid.Row="1" Header="Int32 values" MinWidth="160" HorizontalAlignment="Left"/>
                        <TextBlock Name="CountCast" Grid.Row="1" Grid.Column="1" VerticalAlignment="Center" FontFamily="Consolas"/>
                        <TextBlock Name="CountUnboxed" Grid.Row="1" Grid.Column="2" VerticalAlignment="Center" FontFamily="Consolas"/>
                    </Grid>
                    """,
                swift: """
                    let fruits = try root.findName("Fruits") as! ComboBox
                    let fruitCast = try root.findName("FruitCast") as! TextBlock
                    let fruitUnboxed = try root.findName("FruitUnboxed") as! TextBlock
                    fruits.itemsSource = items(["Apple", "Banana", "Cherry"])
                    fruits.selectedIndex = 0

                    let readFruit = {
                        let value = fruits.selectedItem
                        // The boxed string is an opaque IInspectable to Swift: the cast fails, the unboxing does not.
                        fruitCast.text = "as? String: \\(String(describing: value as? String))"
                        fruitUnboxed.text = "boxedString: \\(boxedString(value) ?? "nil")"
                    }
                    fruits.selectionChanged.addHandler { _, _ in readFruit() }
                    readFruit()
                    """,
                wire: { root in
                    let fruits = try root.findName("Fruits") as! ComboBox
                    let counts = try root.findName("Counts") as! ComboBox
                    let fruitCast = root.textBlock("FruitCast")
                    let fruitUnboxed = root.textBlock("FruitUnboxed")
                    let countCast = root.textBlock("CountCast")
                    let countUnboxed = root.textBlock("CountUnboxed")
                    let sizes: [Int32] = [1, 2, 3]
                    fruits.itemsSource = items(["Apple", "Banana", "Cherry"])
                    counts.itemsSource = items(sizes)
                    fruits.selectedIndex = 0
                    counts.selectedIndex = 0

                    let readFruit = {
                        let value = fruits.selectedItem
                        fruitCast.text = "as? String: \(String(describing: value as? String))"
                        fruitUnboxed.text = "boxedString: \(boxedString(value) ?? "nil")"
                    }
                    let readCount = {
                        let value = counts.selectedItem
                        countCast.text = "as? Int32: \(String(describing: value as? Int32))"
                        countUnboxed.text = "boxedInt32: \(boxedInt32(value).map(String.init) ?? "nil")"
                    }
                    fruits.selectionChanged.addHandler { _, _ in readFruit() }
                    counts.selectionChanged.addHandler { _, _ in readCount() }
                    readFruit()
                    readCount()
                }),
        ]
    }

    private final class Planet {
        init(_ name: String, _ moons: Int) {
            self.name = name
            self.moons = moons
        }

        let name: String
        let moons: Int
    }
}
