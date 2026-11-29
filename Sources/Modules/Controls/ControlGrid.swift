import RsUI
import WinUI

/// All 页与分组页共用的条目磁贴网格，对应上游的 ControlItemTemplate。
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
    return tile
}

private let tileXAML = """
<Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
      Width="300" Height="96" Padding="8"
      Background="{ThemeResource ControlFillColorDefaultBrush}"
      BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}" BorderThickness="1" CornerRadius="8">
    <Grid RowDefinitions="Auto,*">
        <TextBlock Name="Title" VerticalAlignment="Bottom" TextLineBounds="TrimToCapHeight"
                   Style="{StaticResource BodyStrongTextBlockStyle}" TextWrapping="NoWrap"
                   TextTrimming="CharacterEllipsis"/>
        <TextBlock Name="Subtitle" Grid.Row="1" Style="{StaticResource CaptionTextBlockStyle}"
                   Foreground="{ThemeResource TextFillColorSecondaryBrush}" TextTrimming="WordEllipsis"/>
    </Grid>
</Grid>
"""
