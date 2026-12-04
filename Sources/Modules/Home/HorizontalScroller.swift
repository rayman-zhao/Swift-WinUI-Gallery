import RsUI
import WinUI

/// 横向滚动条，对应上游的 HorizontalScrollContainer：内容两侧留 36 的边距，滚得动时两端显示翻页按钮。
/// 事件闭包弱引用本对象，否则与事件源互持、视图丢弃后这段子树也不释放；对象由调用方持有。
final class HorizontalScroller {
    let root: Grid

    private let scroller: ScrollViewer
    private let scrollBack: Button
    private let scrollForward: Button

    init(content: UIElement) {
        root = App.context.requireXaml(withString: xaml, trTable: "HomeModule")
        let contentHost: ContentPresenter = root.requireElement("ContentHost")
        contentHost.content = content
        scroller = root.requireElement("Scroller")
        scrollBack = root.requireElement("ScrollBackButton")
        scrollForward = root.requireElement("ScrollForwardButton")
        scroller.viewChanging.addHandler { [weak self] _, _ in self?.updateScrollButtons() }
        scroller.sizeChanged.addHandler { [weak self] _, _ in self?.updateScrollButtons() }
        scrollBack.click.addHandler { [weak self] _, _ in
            self?.scrollBy(-1)
            // 到头后本按钮随即隐藏，焦点交给另一个按钮。
            _ = try? self?.scrollForward.focus(.programmatic)
        }
        scrollForward.click.addHandler { [weak self] _, _ in
            self?.scrollBy(1)
            _ = try? self?.scrollBack.focus(.programmatic)
        }
    }

    private func scrollBy(_ viewports: Double) {
        _ = try? scroller.changeView(scroller.horizontalOffset + viewports * scroller.viewportWidth, nil, nil)
    }

    /// 滚动条到头的一侧按钮隐藏。
    private func updateScrollButtons() {
        scrollBack.visibility = scroller.horizontalOffset > 1 ? .visible : .collapsed
        scrollForward.visibility = scroller.horizontalOffset < scroller.scrollableWidth - 1 ? .visible : .collapsed
    }
}

// 滚动按钮沿用上游 HorizontalScrollContainer 的 ScrollButtonStyle（FlipView 翻页按钮的观感），
// 各状态的 Storyboard 换成等价的离散 Setter。
// TODO: 上游按钮图标是随状态变化的 AnimatedIcon，这里是静态的 FontIcon。
private let xaml = """
    <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
          xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
        <Grid.Resources>
            <ResourceDictionary>
                <Style x:Key="ScrollButtonStyle" TargetType="Button">
                    <Setter Property="Background" Value="{ThemeResource FlipViewNextPreviousButtonBackground}"/>
                    <Setter Property="BackgroundSizing" Value="InnerBorderEdge"/>
                    <Setter Property="Foreground" Value="{ThemeResource ButtonForeground}"/>
                    <Setter Property="BorderBrush" Value="{ThemeResource FlipViewNextPreviousButtonBorderBrush}"/>
                    <Setter Property="BorderThickness" Value="1"/>
                    <Setter Property="Padding" Value="0"/>
                    <Setter Property="HorizontalAlignment" Value="Left"/>
                    <Setter Property="VerticalAlignment" Value="Center"/>
                    <Setter Property="FontFamily" Value="{ThemeResource ContentControlThemeFontFamily}"/>
                    <Setter Property="FontWeight" Value="Normal"/>
                    <Setter Property="FontSize" Value="{ThemeResource ControlContentThemeFontSize}"/>
                    <Setter Property="UseSystemFocusVisuals" Value="{StaticResource UseSystemFocusVisuals}"/>
                    <Setter Property="FocusVisualMargin" Value="-3"/>
                    <Setter Property="CornerRadius" Value="{ThemeResource ControlCornerRadius}"/>
                    <Setter Property="Template">
                        <Setter.Value>
                            <ControlTemplate TargetType="Button">
                                <ContentPresenter Name="ContentPresenter" Padding="{TemplateBinding Padding}"
                                                  HorizontalContentAlignment="{TemplateBinding HorizontalContentAlignment}"
                                                  VerticalContentAlignment="{TemplateBinding VerticalContentAlignment}"
                                                  AutomationProperties.AccessibilityView="Raw"
                                                  Background="{TemplateBinding Background}" BackgroundSizing="{TemplateBinding BackgroundSizing}"
                                                  BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}"
                                                  Content="{TemplateBinding Content}" ContentTemplate="{TemplateBinding ContentTemplate}"
                                                  ContentTransitions="{TemplateBinding ContentTransitions}" CornerRadius="{TemplateBinding CornerRadius}">
                                    <ContentPresenter.BackgroundTransition>
                                        <BrushTransition Duration="0:0:0.083"/>
                                    </ContentPresenter.BackgroundTransition>
                                    <VisualStateManager.VisualStateGroups>
                                        <VisualStateGroup x:Name="CommonStates">
                                            <VisualState x:Name="Normal"/>
                                            <VisualState x:Name="PointerOver">
                                                <VisualState.Setters>
                                                    <Setter Target="ContentPresenter.Background"
                                                            Value="{ThemeResource FlipViewNextPreviousButtonBackgroundPointerOver}"/>
                                                    <Setter Target="ContentPresenter.BorderBrush"
                                                            Value="{ThemeResource FlipViewNextPreviousButtonBorderBrushPointerOver}"/>
                                                    <Setter Target="ContentPresenter.Foreground"
                                                            Value="{ThemeResource FlipViewNextPreviousArrowForegroundPointerOver}"/>
                                                </VisualState.Setters>
                                            </VisualState>
                                            <VisualState x:Name="Pressed">
                                                <VisualState.Setters>
                                                    <Setter Target="ContentPresenter.Background"
                                                            Value="{ThemeResource FlipViewNextPreviousButtonBackgroundPressed}"/>
                                                    <Setter Target="ContentPresenter.BorderBrush"
                                                            Value="{ThemeResource FlipViewNextPreviousButtonBorderBrushPressed}"/>
                                                    <Setter Target="ContentPresenter.Foreground"
                                                            Value="{ThemeResource FlipViewNextPreviousArrowForegroundPressed}"/>
                                                </VisualState.Setters>
                                            </VisualState>
                                            <VisualState x:Name="Disabled">
                                                <VisualState.Setters>
                                                    <Setter Target="ContentPresenter.Background" Value="{ThemeResource ButtonBackgroundDisabled}"/>
                                                    <Setter Target="ContentPresenter.BorderBrush" Value="{ThemeResource ButtonBorderBrushDisabled}"/>
                                                    <Setter Target="ContentPresenter.Foreground" Value="{ThemeResource ButtonForegroundDisabled}"/>
                                                </VisualState.Setters>
                                            </VisualState>
                                        </VisualStateGroup>
                                    </VisualStateManager.VisualStateGroups>
                                </ContentPresenter>
                            </ControlTemplate>
                        </Setter.Value>
                    </Setter>
                </Style>
            </ResourceDictionary>
        </Grid.Resources>
        <ScrollViewer Name="Scroller" HorizontalScrollBarVisibility="Hidden" HorizontalScrollMode="Enabled"
                      VerticalScrollBarVisibility="Hidden" VerticalScrollMode="Disabled">
            <ContentPresenter Name="ContentHost" Margin="36,0,36,0"/>
        </ScrollViewer>
        <Button Name="ScrollBackButton" Width="16" Height="38" Margin="8,-16,0,0" Visibility="Collapsed"
                AutomationProperties.Name="{x:Tr Scroll left}" Style="{StaticResource ScrollButtonStyle}"
                ToolTipService.ToolTip="{x:Tr Scroll left}">
            <FontIcon FontSize="{ThemeResource FlipViewButtonFontSize}" Glyph="&#xEDD9;"/>
        </Button>
        <Button Name="ScrollForwardButton" Width="16" Height="38" Margin="0,-16,8,0" HorizontalAlignment="Right"
                AutomationProperties.Name="{x:Tr Scroll right}" Style="{StaticResource ScrollButtonStyle}"
                ToolTipService.ToolTip="{x:Tr Scroll right}">
            <FontIcon FontSize="{ThemeResource FlipViewButtonFontSize}" Glyph="&#xEDDA;"/>
        </Button>
    </Grid>
    """
