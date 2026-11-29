import RsUI
import WinUI
import WindowsFoundation

/// All 页与分组页共用的条目磁贴网格，对应上游的 ControlItemTemplate（宽布局）。
func makeControlGrid(_ items: [ControlItem], open: @escaping @MainActor (ControlItem) -> Void) -> UIElement {
    let grid = GridView()
    grid.padding = Thickness(left: 24, top: 16, right: 24, bottom: 36)
    grid.isItemClickEnabled = true
    grid.isSwipeEnabled = false
    grid.selectionMode = .none
    // 点击回读的是条目元素本身，投影包装没有身份可比，靠 name 反查注册表。
    grid.itemClick.addHandler { _, args in
        guard let id = (args?.clickedItem as? FrameworkElement)?.name,
            let item = ControlRegistry.shared.item(withID: id)
        else { return }
        open(item)
    }

    for item in items.sorted(by: { $0.localizedTitle < $1.localizedTitle }) {
        grid.items.append(makeControlTile(item))
    }
    return grid
}

private func makeControlTile(_ item: ControlItem) -> UIElement {
    let tile: Grid = App.context.requireXamlView(withString: tileXAML)
    tile.name = item.id
    let title: TextBlock = tile.requireElement("Title")
    title.text = item.localizedTitle
    let subtitle: TextBlock = tile.requireElement("Subtitle")
    subtitle.text = item.localizedSubtitle

    let icon: Image = tile.requireElement("Icon")
    if let path = App.context.resourceBundle.path(forResource: item.image, ofType: "png") {
        let bitmap = BitmapImage()
        bitmap.uriSource = Uri(path)
        icon.source = bitmap
    } else {
        icon.visibility = .collapsed
    }
    return tile
}

private let tileXAML = """
<Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
      Width="300" Height="96" Padding="8" ColumnSpacing="16"
      Background="{ThemeResource ControlFillColorDefaultBrush}"
      BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}" BorderThickness="1" CornerRadius="8">
    <Grid ColumnDefinitions="Auto,*" RowDefinitions="Auto,*">
        <Image Name="Icon" Grid.RowSpan="2" Width="32" Margin="8,12,16,0"
               VerticalAlignment="Top" Stretch="Uniform"/>
        <TextBlock Name="Title" Grid.Column="1" Margin="0,12,0,0" VerticalAlignment="Bottom"
                   TextLineBounds="TrimToCapHeight" Style="{StaticResource BodyStrongTextBlockStyle}"
                   TextWrapping="NoWrap" TextTrimming="CharacterEllipsis"/>
        <TextBlock Name="Subtitle" Grid.Row="1" Grid.Column="1" Style="{StaticResource CaptionTextBlockStyle}"
                   Foreground="{ThemeResource TextFillColorSecondaryBrush}" TextTrimming="WordEllipsis"/>
    </Grid>
</Grid>
"""
