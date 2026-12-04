import RsUI
import WinUI
import WindowsFoundation

/// All 页、分组页与 Home 页共用的条目磁贴网格，对应上游的 ControlItemTemplate（宽布局）。
/// - Parameter itemMargin: 磁贴间距。加在条目容器而不是磁贴上，容器悬停时的圆角高亮才与磁贴等大。
/// - Parameter sorted: 按标题排序；收藏按收藏先后列出。
public func makeControlGrid(
    _ items: [ControlItem],
    padding: Thickness = Thickness(left: 24, top: 16, right: 24, bottom: 36),
    itemMargin: Thickness = Thickness(left: 12, top: 0, right: 0, bottom: 12),
    sorted: Bool = true,
    open: @escaping @MainActor (ControlItem) -> Void
) -> UIElement {
    let grid: GridView = App.context.requireXaml(withString: gridXAML(padding: padding, itemMargin: itemMargin))
    // 点击回读的是条目元素本身，投影包装没有身份可比，靠 name 反查注册表。
    // TODO: 上游回到页面时把键盘焦点还给上次点击的磁贴（ItemsPageBase.OnItemGridViewLoaded），
    // 并把网格最后一项的向下焦点指向自己（OnItemGridViewContainerContentChanging）；都没做。
    // TODO: 上游点击磁贴以 DrillIn 转场进入条目页，这里没有转场。
    grid.itemClick.addHandler { _, args in
        guard let id = (args?.clickedItem as? FrameworkElement)?.name,
            let item = ControlRegistry.shared.item(withID: id)
        else { return }
        open(item)
    }

    for item in sorted ? items.sorted(by: { $0.localizedTitle < $1.localizedTitle }) : items {
        grid.items.append(makeControlTile(item))
    }
    return grid
}

private func gridXAML(padding: Thickness, itemMargin: Thickness) -> String {
    """
    <GridView xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
              xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
              Padding="\(padding.left),\(padding.top),\(padding.right),\(padding.bottom)"
              IsItemClickEnabled="True" IsSwipeEnabled="False" SelectionMode="None">
        <GridView.Resources>
            <CornerRadius x:Key="GridViewItemCornerRadius">8</CornerRadius>
        </GridView.Resources>
        <GridView.ItemContainerStyle>
            <Style TargetType="GridViewItem" BasedOn="{StaticResource DefaultGridViewItemStyle}">
                <Setter Property="Margin" Value="\(itemMargin.left),\(itemMargin.top),\(itemMargin.right),\(itemMargin.bottom)"/>
            </Style>
        </GridView.ItemContainerStyle>
    </GridView>
    """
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

// TODO: 上游 ControlItemTemplate 在窄窗口（宽度 < 640）下磁贴变为 120 高、宽度自适应，副标题被截断时有 ToolTip；
// 这里只有宽布局，也没有 ToolTip。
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
