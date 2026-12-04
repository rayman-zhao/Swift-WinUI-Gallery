import ControlsModule
import RsUI
import WinUI
import WindowsFoundation

/// 主页：横幅、Recent / Favorites 筛选和对应的条目列表，整页滚动，对应上游的 HomePage。
final class HomePage: GalleryPage {
    private var pageHeader: HomePageHeader?
    private var recentScroller: HorizontalScroller?

    init() {
        super.init(url: hostURL, title: { tr("Home") })
    }

    /// 视图不缓存，每次导航到本页都由框架经 makeView 重建，同上游每次导航都是新的页面：
    /// 筛选条的选中项与面板总是一起生成，收藏与最近访问也是当前值。
    override var view: UIElement? {
        get { nil }
        set {}
    }

    override func makeView() -> UIElement {
        let root: ScrollViewer = App.context.requireXaml(withString: xaml, trTable: "HomeModule")
        let pageHeader = HomePageHeader()
        self.pageHeader = pageHeader
        let headerHost: Grid = root.requireElement("HeaderHost")
        headerHost.children.append(pageHeader.root)

        let filterBar: SelectorBar = root.requireElement("FilterBar")
        let favoritesFilter: SelectorBarItem = root.requireElement("FavoritesFilter")
        let switchHost: Border = root.requireElement("SwitchHost")
        // 事件触发那一刻条目容器的 isSelected 还是旧值（先选中新的、后取消旧的），只能读 SelectorBar 自己的 selectedItem。
        let showPanel = { [weak self] in
            guard let self else { return }
            let isFavorites = filterBar.selectedItem?.name == favoritesFilter.name
            switchHost.child = isFavorites ? self.makeFavoritesPanel() : self.makeRecentPanel()
        }
        filterBar.selectionChanged.addHandler { _, _ in showPanel() }
        showPanel()
        return root
    }

    private func makeRecentPanel() -> UIElement {
        let panel = StackPanel()
        panel.spacing = 12
        let visited = validItems(RecentlyVisited.current.ids) { RecentlyVisited.remove($0) }
        if !visited.isEmpty {
            panel.children.append(heading(tr("Recently visited")))
            let scroller = HorizontalScroller(content: makeGrid(visited, sorted: false))
            // 同上游：这一行贴着页面两侧滚动，负边距抵消面板两侧的 36。
            scroller.root.margin = Thickness(left: -36, top: 0, right: -36, bottom: 12)
            recentScroller = scroller
            panel.children.append(scroller.root)
        }
        panel.children.append(heading(tr("Recently added or updated")))
        panel.children.append(makeGrid(ControlRegistry.shared.allItems.filter { $0.isNew || $0.isUpdated }, sorted: true))
        return panel
    }

    private func makeFavoritesPanel() -> UIElement {
        let panel: StackPanel = App.context.requireXaml(withString: favoritesXAML, trTable: "HomeModule")
        let items = validItems(Favorites.current.ids) { Favorites.set(false, for: $0) }
        let fallback: StackPanel = panel.requireElement("Fallback")
        fallback.visibility = items.isEmpty ? .visible : .collapsed
        if !items.isEmpty {
            panel.children.insertAt(0, makeGrid(items, sorted: false))
        }
        return panel
    }

    /// 对应上游的 GetValidItems：按存储顺序解析出条目，条目已不在注册表里的 id 顺手清出偏好。
    private func validItems(_ ids: [String], forget: (String) -> Void) -> [ControlItem] {
        let registry = ControlRegistry.shared
        var items: [ControlItem] = []
        for id in ids {
            if let item = registry.item(withID: id) {
                items.append(item)
            } else {
                forget(id)
            }
        }
        return items
    }

    private func makeGrid(_ items: [ControlItem], sorted: Bool) -> UIElement {
        makeControlGrid(
            items, padding: Thickness(), itemMargin: Thickness(left: 0, top: 0, right: 12, bottom: 12), sorted: sorted
        ) { [weak self] item in
            self?.context?.open(item.url)
        }
    }

    private func heading(_ text: String) -> TextBlock {
        let block: TextBlock = App.context.requireXaml(
            withString: """
                <TextBlock xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" FontSize="16"
                           Style="{StaticResource BodyStrongTextBlockStyle}" AutomationProperties.HeadingLevel="Level2"/>
                """)
        block.text = text
        return block
    }
}

private var favoritesXAML: String {
    """
    <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
        <StackPanel Name="Fallback" Margin="24,36">
            <Image Height="36" Source="\(imageSource("RatingControl"))"/>
            <TextBlock Margin="0,8,0,8" HorizontalAlignment="Center" Style="{StaticResource BodyStrongTextBlockStyle}"
                       Text="{x:Tr No favorites yet}"/>
            <TextBlock HorizontalAlignment="Center" Foreground="{ThemeResource TextFillColorSecondaryBrush}"
                       Style="{StaticResource BodyTextBlockStyle}" TextAlignment="Center"
                       Text="{x:Tr Favorite samples by clicking the star icon on the sample page.}"/>
        </StackPanel>
    </StackPanel>
    """
}

// Recent / Favorites 筛选条是上游 Styles/SelectorBar.xaml 的 TokenView 两个样式，改写自上游：
// 按主题别名的 TokenItem* 画刷直接写成对应的主题资源，各状态的 Storyboard 换成等价的离散 Setter。
// TODO: 上游给三个条目网格设了自动化的名称和 Id，页面根元素设了 HighContrastAdjustment="None"；这里都没设。
// TODO: 上游两个面板用 Community Toolkit 的隐式动画（出现时位移 0.4 秒加淡入 0.2 秒，消失也有动画）；
// 这里只有 WinUI 内置的进入动画，没有消失动画。
private let xaml = """
    <ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                  xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                  VerticalScrollBarVisibility="Auto" CornerRadius="0">
        <Grid>
            <Grid.Resources>
                <ResourceDictionary>
                    <Style x:Key="TokenSelectorBarStyle" TargetType="SelectorBar">
                        <Setter Property="HorizontalAlignment" Value="Left"/>
                        <Setter Property="VerticalAlignment" Value="Top"/>
                        <Setter Property="IsTabStop" Value="False"/>
                        <Setter Property="TabNavigation" Value="Once"/>
                        <Setter Property="Padding" Value="{ThemeResource SelectorBarPadding}"/>
                        <Setter Property="Template">
                            <Setter.Value>
                                <ControlTemplate TargetType="SelectorBar">
                                    <Grid Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                                          ColumnDefinitions="Auto" CornerRadius="{TemplateBinding CornerRadius}" RowDefinitions="Auto">
                                        <Grid.ChildrenTransitions>
                                            <TransitionCollection>
                                                <RepositionThemeTransition/>
                                            </TransitionCollection>
                                        </Grid.ChildrenTransitions>
                                        <ItemsView Name="PART_ItemsView" MaxWidth="{TemplateBinding MaxWidth}" MaxHeight="{TemplateBinding MaxHeight}"
                                                   Padding="{TemplateBinding Padding}" ItemsSource="{TemplateBinding Items}"
                                                   TabNavigation="{TemplateBinding TabNavigation}">
                                            <ItemsView.Layout>
                                                <StackLayout Orientation="Horizontal" Spacing="8"/>
                                            </ItemsView.Layout>
                                        </ItemsView>
                                    </Grid>
                                </ControlTemplate>
                            </Setter.Value>
                        </Setter>
                    </Style>
                    <Style x:Key="TokenSelectorBarItemStyle" TargetType="SelectorBarItem">
                        <Setter Property="BackgroundSizing" Value="OuterBorderEdge"/>
                        <Setter Property="Background" Value="{ThemeResource ControlFillColorDefaultBrush}"/>
                        <Setter Property="Foreground" Value="{ThemeResource TextFillColorPrimaryBrush}"/>
                        <Setter Property="BorderBrush" Value="{ThemeResource ControlStrokeColorDefaultBrush}"/>
                        <Setter Property="BorderThickness" Value="1"/>
                        <Setter Property="Padding" Value="23,5,23,6"/>
                        <Setter Property="CornerRadius" Value="16"/>
                        <Setter Property="HorizontalAlignment" Value="Left"/>
                        <Setter Property="VerticalAlignment" Value="Center"/>
                        <Setter Property="FocusVisualMargin" Value="{ThemeResource SelectorBarItemFocusVisualMargin}"/>
                        <Setter Property="FontFamily" Value="{ThemeResource ContentControlThemeFontFamily}"/>
                        <Setter Property="FontWeight" Value="Normal"/>
                        <Setter Property="FontSize" Value="{ThemeResource ControlContentThemeFontSize}"/>
                        <Setter Property="UseSystemFocusVisuals" Value="{StaticResource UseSystemFocusVisuals}"/>
                        <Setter Property="Template">
                            <Setter.Value>
                                <ControlTemplate TargetType="SelectorBarItem">
                                    <Grid Name="PART_ContainerRoot" Background="{TemplateBinding Background}"
                                          BackgroundSizing="{TemplateBinding BackgroundSizing}" BorderBrush="{TemplateBinding BorderBrush}"
                                          BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="{TemplateBinding CornerRadius}">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="Auto"/>
                                            <ColumnDefinition Width="Auto"/>
                                        </Grid.ColumnDefinitions>
                                        <Grid.RowDefinitions>
                                            <RowDefinition Height="Auto"/>
                                            <RowDefinition Height="Auto"/>
                                        </Grid.RowDefinitions>
                                        <Grid.BackgroundTransition>
                                            <BrushTransition Duration="0:0:0.083"/>
                                        </Grid.BackgroundTransition>
                                        <StackPanel Grid.Column="1" Margin="{TemplateBinding Padding}"
                                                    HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}"
                                                    VerticalAlignment="{TemplateBinding VerticalContentAlignment}" Orientation="Horizontal"
                                                    Spacing="{ThemeResource SelectorBarItemSpacing}">
                                            <ContentPresenter Name="PART_IconVisual" Margin="{ThemeResource SelectorBarItemIconVisualMargin}"
                                                              Content="{TemplateBinding Icon}" Foreground="{TemplateBinding Foreground}"
                                                              RenderTransformOrigin="0.5,0.5">
                                                <ContentPresenter.RenderTransform>
                                                    <ScaleTransform ScaleX="{ThemeResource SelectorBarItemIconScale}"
                                                                    ScaleY="{ThemeResource SelectorBarItemIconScale}"/>
                                                </ContentPresenter.RenderTransform>
                                            </ContentPresenter>
                                            <TextBlock Name="PART_TextVisual" Margin="{ThemeResource SelectorBarItemTextVisualMargin}"
                                                       FontFamily="{TemplateBinding FontFamily}" FontSize="{TemplateBinding FontSize}"
                                                       FontWeight="{TemplateBinding FontWeight}" Foreground="{TemplateBinding Foreground}"
                                                       Text="{TemplateBinding Text}" TextWrapping="Wrap"/>
                                        </StackPanel>
                                        <VisualStateManager.VisualStateGroups>
                                            <VisualStateGroup x:Name="CombinedStates">
                                                <VisualState x:Name="UnselectedNormal"/>
                                                <VisualState x:Name="UnselectedPointerOver">
                                                    <VisualState.Setters>
                                                        <Setter Target="PART_TextVisual.Foreground" Value="{ThemeResource TextFillColorPrimaryBrush}"/>
                                                        <Setter Target="PART_IconVisual.Foreground" Value="{ThemeResource TextFillColorPrimaryBrush}"/>
                                                        <Setter Target="PART_ContainerRoot.Background" Value="{ThemeResource ControlFillColorSecondaryBrush}"/>
                                                        <Setter Target="PART_ContainerRoot.BorderBrush" Value="{ThemeResource ControlStrokeColorDefaultBrush}"/>
                                                    </VisualState.Setters>
                                                </VisualState>
                                                <VisualState x:Name="UnselectedPressed">
                                                    <VisualState.Setters>
                                                        <Setter Target="PART_TextVisual.Foreground" Value="{ThemeResource TextFillColorSecondaryBrush}"/>
                                                        <Setter Target="PART_IconVisual.Foreground" Value="{ThemeResource TextFillColorSecondaryBrush}"/>
                                                        <Setter Target="PART_ContainerRoot.Background" Value="{ThemeResource ControlFillColorSecondaryBrush}"/>
                                                        <Setter Target="PART_ContainerRoot.BorderBrush" Value="{ThemeResource ControlStrokeColorDefaultBrush}"/>
                                                    </VisualState.Setters>
                                                </VisualState>
                                                <VisualState x:Name="SelectedNormal">
                                                    <VisualState.Setters>
                                                        <Setter Target="PART_TextVisual.Foreground" Value="{ThemeResource TextOnAccentFillColorPrimaryBrush}"/>
                                                        <Setter Target="PART_IconVisual.Foreground" Value="{ThemeResource TextOnAccentFillColorPrimaryBrush}"/>
                                                        <Setter Target="PART_ContainerRoot.Background" Value="{ThemeResource AccentFillColorDefaultBrush}"/>
                                                        <Setter Target="PART_ContainerRoot.BorderBrush" Value="{ThemeResource AccentFillColorDefaultBrush}"/>
                                                    </VisualState.Setters>
                                                </VisualState>
                                                <VisualState x:Name="SelectedPointerOver">
                                                    <VisualState.Setters>
                                                        <Setter Target="PART_TextVisual.Foreground" Value="{ThemeResource TextOnAccentFillColorPrimaryBrush}"/>
                                                        <Setter Target="PART_IconVisual.Foreground" Value="{ThemeResource TextOnAccentFillColorPrimaryBrush}"/>
                                                        <Setter Target="PART_ContainerRoot.Background" Value="{ThemeResource AccentFillColorSecondaryBrush}"/>
                                                        <Setter Target="PART_ContainerRoot.BorderBrush" Value="{ThemeResource AccentFillColorSecondaryBrush}"/>
                                                    </VisualState.Setters>
                                                </VisualState>
                                                <VisualState x:Name="SelectedPressed">
                                                    <VisualState.Setters>
                                                        <Setter Target="PART_TextVisual.Foreground" Value="{ThemeResource TextOnAccentFillColorSecondaryBrush}"/>
                                                        <Setter Target="PART_IconVisual.Foreground" Value="{ThemeResource TextOnAccentFillColorSecondaryBrush}"/>
                                                        <Setter Target="PART_ContainerRoot.Background" Value="{ThemeResource AccentFillColorTertiaryBrush}"/>
                                                        <Setter Target="PART_ContainerRoot.BorderBrush" Value="{ThemeResource AccentFillColorTertiaryBrush}"/>
                                                    </VisualState.Setters>
                                                </VisualState>
                                            </VisualStateGroup>
                                        </VisualStateManager.VisualStateGroups>
                                    </Grid>
                                </ControlTemplate>
                            </Setter.Value>
                        </Setter>
                    </Style>
                </ResourceDictionary>
            </Grid.Resources>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
            </Grid.RowDefinitions>
            <Grid Name="HeaderHost"/>
            <SelectorBar Name="FilterBar" Grid.Row="1" Margin="36,24,0,16" HorizontalAlignment="Center"
                         Style="{StaticResource TokenSelectorBarStyle}">
                <SelectorBarItem Text="{x:Tr Recent}" IsSelected="True" Style="{StaticResource TokenSelectorBarItemStyle}">
                    <SelectorBarItem.Icon>
                        <FontIcon Glyph="&#xE823;"/>
                    </SelectorBarItem.Icon>
                </SelectorBarItem>
                <SelectorBarItem Name="FavoritesFilter" Text="{x:Tr Favorites}" Style="{StaticResource TokenSelectorBarItemStyle}">
                    <SelectorBarItem.Icon>
                        <FontIcon Glyph="&#xE734;"/>
                    </SelectorBarItem.Icon>
                </SelectorBarItem>
            </SelectorBar>
            <Border Name="SwitchHost" Grid.Row="2" Margin="36,0,36,36">
                <Border.ChildTransitions>
                    <TransitionCollection>
                        <EntranceThemeTransition FromVerticalOffset="24" IsStaggeringEnabled="False"/>
                    </TransitionCollection>
                </Border.ChildTransitions>
            </Border>
        </Grid>
    </ScrollViewer>
    """
