import Foundation
import RsUI
import UWP
import WinUI
import WindowsFoundation

/// 一个示例的视图，对应上游的 ControlExample：标题行，下面是一张卡片——演示区（右侧可选输出、选项栏）
/// 和 Source code 折叠区。示例主题只作用于演示区（同上游的 SampleThemeListener 不包 Expander），页面按 ExampleContainer 找到它。
func makeControlExample(_ example: ControlExample) -> UserControl {
    let root: UserControl = App.context.requireXaml(withString: xaml, trTable: "ControlsModule")

    let headerText: TextBlock = root.requireElement("HeaderText")
    headerText.text = example.header
    let headerRow: StackPanel = root.requireElement("HeaderRow")
    headerRow.visibility = example.header.isEmpty ? .collapsed : .visible

    let prosePresenter: ContentPresenter = root.requireElement("ProsePresenter")
    prosePresenter.visibility = example.prose == nil ? .collapsed : .visible
    prosePresenter.content = example.prose

    // 示例的 16 px 上边距落在第一行可见的内容上：有标题时在标题行（写在它的边距里），没有标题时挪到卡片上。
    let card: Grid = root.requireElement("Card")
    card.margin = example.header.isEmpty ? Thickness(left: 0, top: 16, right: 0, bottom: 0) : Thickness()

    let examplePresenter: ContentPresenter = root.requireElement("ExamplePresenter")
    examplePresenter.horizontalContentAlignment = example.stretches ? .stretch : .left
    examplePresenter.content = example.example
    let outputPanel: StackPanel = root.requireElement("OutputPanel")
    outputPanel.visibility = example.output == nil ? .collapsed : .visible
    let outputPresenter: ContentPresenter = root.requireElement("OutputPresenter")
    outputPresenter.content = example.output
    let optionsPresenter: ContentPresenter = root.requireElement("OptionsPresenter")
    optionsPresenter.visibility = example.options == nil ? .collapsed : .visible
    optionsPresenter.content = example.options

    // 源码区：有源码的语言各一个标签，先显示第一个；只留一份代码文本，切换标签时换掉。
    let languages = [("XAML", example.xaml), ("Swift", example.swift)].compactMap { name, code in
        code.map { (name: name, code: $0) }
    }
    let sourceCode: Expander = root.requireElement("SourceCode")
    sourceCode.visibility = languages.isEmpty ? .collapsed : .visible
    if !languages.isEmpty {
        let languageBar: SelectorBar = root.requireElement("LanguageBar")
        var items: [SelectorBarItem] = []
        for language in languages {
            let item = SelectorBarItem()
            item.name = language.name
            item.text = language.name
            languageBar.items.append(item)
            items.append(item)
        }
        items.first?.isSelected = true

        let codeText: TextBlock = root.requireElement("Code")
        let copyButton: Button = root.requireElement("CopyButton")
        let show = {
            guard let name = languageBar.selectedItem?.name, let code = languages.first(where: { $0.name == name })?.code
            else { return }
            codeText.text = code.trimmingCharacters(in: .whitespacesAndNewlines)
            try? AutomationProperties.setName(copyButton, tr("Copy \(name) Code"))
        }
        languageBar.selectionChanged.addHandler { _, _ in show() }
        show()
        copyButton.click.addHandler { _, _ in
            let package = DataPackage()
            try? package.setText(codeText.text)
            try? Clipboard.setContent(package)
        }
    }
    return root
}

// TODO: 上游用 ColorCode 库给代码做语法高亮（XAML / C#），Swift 侧没有现成库，这里先纯等宽显示。
// TODO: 上游的复制按钮是带成功动画的 CopyButton（复制后对勾淡入），并在选中文字或横向滚动时隐藏；
// 这里只是图标按钮。同上游代码折行显示；代码文本右侧多留的空白是按钮的宽度，折行的长行不压到按钮下面。
// TODO: 上游切换 XAML / C# 标签时代码区有位移加淡入的隐式动画（Community Toolkit），这里没有。
// 没写的上游部分：实验性示例的 InfoBar 与外框（实验性条目已移除），以及"需要更高版本 Windows"的错误提示。
// 示例行是星号行（同上游）：示例独占页面时撑满页头以下的剩余高度；叠放在 StackPanel 里时等于按内容高度。
// 根不带边距：上游 ControlExample 自带的 16 px 上边距和标题行的 12 px 都落在标题行上（无标题时 16 px 由代码挪到卡片上）。
// 示例前面的说明文字（prose）排在它上面，上下各 12，对应上游页面 StackPanel 的行距。
// 根是 UserControl：状态触发器只在 Page / UserControl 的内容根（控件的 implementation root）上被求值，
// 页面不是 Page，窄窗口布局（选项栏移到示例下方）要靠这层包装才会切换。
private let xaml = """
    <UserControl xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                 xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
        <Grid Name="Root" RowDefinitions="Auto,Auto,*">
            <ContentPresenter Name="ProsePresenter" Margin="0,12,0,12"/>
            <StackPanel Name="HeaderRow" Grid.Row="1" Margin="0,28,0,12" Orientation="Horizontal" Spacing="8">
                <TextBlock Name="HeaderText" VerticalAlignment="Center" Style="{ThemeResource BodyStrongTextBlockStyle}"
                           AutomationProperties.HeadingLevel="Level3" TextWrapping="Wrap"/>
            </StackPanel>
            <Grid Name="Card" Grid.Row="2" RowDefinitions="*,Auto">
                <Grid Name="ExampleContainer" CornerRadius="8,8,0,0"
                      Background="{ThemeResource SolidBackgroundFillColorBaseBrush}"
                      BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}" BorderThickness="1">
                    <Grid.RowDefinitions>
                        <RowDefinition/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition/>
                        <ColumnDefinition Width="Auto" MaxWidth="320"/>
                        <ColumnDefinition Width="Auto" MaxWidth="320"/>
                    </Grid.ColumnDefinitions>
                    <ContentPresenter Name="ExamplePresenter" Padding="12" HorizontalAlignment="Stretch" VerticalAlignment="Stretch"
                                      HorizontalContentAlignment="Left" CornerRadius="8,8,0,0"/>
                    <StackPanel Name="OutputPanel" Grid.Column="1" Margin="0,12,12,12" Padding="16" HorizontalAlignment="Right"
                                VerticalAlignment="Stretch" CornerRadius="8"
                                Background="{ThemeResource SolidBackgroundFillColorBaseBrush}">
                        <TextBlock Text="{x:Tr Output:}"/>
                        <ContentPresenter Name="OutputPresenter"/>
                    </StackPanel>
                    <ContentPresenter Name="OptionsPresenter" Grid.Column="2" Padding="16"
                                      HorizontalAlignment="Stretch" VerticalAlignment="Stretch"
                                      Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                                      BorderBrush="{ThemeResource DividerStrokeColorDefaultBrush}" BorderThickness="1,0,0,0"
                                      CornerRadius="0,8,0,0"/>
                </Grid>
                <Expander Name="SourceCode" Grid.Row="1" Padding="0" HorizontalAlignment="Stretch"
                          HorizontalContentAlignment="Stretch" Background="{ThemeResource CardBackgroundFillColorSecondaryBrush}"
                          CornerRadius="0,0,8,8">
                    <Expander.Header>
                        <TextBlock Text="{x:Tr Source code}"/>
                    </Expander.Header>
                    <Grid RowDefinitions="Auto,*" RowSpacing="16">
                        <SelectorBar Name="LanguageBar" Margin="4,0,0,0"/>
                        <Grid Grid.Row="1">
                            <TextBlock Name="Code" Padding="16,0,56,16" MinHeight="30" FontFamily="Consolas, Cascadia Code"
                                       TextWrapping="Wrap" IsTextSelectionEnabled="True"/>
                            <Border Margin="0,0,8,0" HorizontalAlignment="Right" VerticalAlignment="Top"
                                    Background="{ThemeResource ControlOnImageFillColorDefaultBrush}"
                                    CornerRadius="{ThemeResource ControlCornerRadius}">
                                <Button Name="CopyButton" Padding="6" FontSize="16" CornerRadius="{ThemeResource ControlCornerRadius}"
                                        FontFamily="{ThemeResource SymbolThemeFontFamily}"
                                        ToolTipService.ToolTip="{x:Tr Copy to clipboard}">
                                    <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                </Button>
                            </Border>
                        </Grid>
                    </Grid>
                </Expander>
            </Grid>
            <VisualStateManager.VisualStateGroups>
                <VisualStateGroup>
                    <VisualState x:Name="IntermediateLayout">
                        <VisualState.StateTriggers>
                            <AdaptiveTrigger MinWindowWidth="740"/>
                        </VisualState.StateTriggers>
                    </VisualState>
                    <VisualState x:Name="PhoneLayout">
                        <VisualState.StateTriggers>
                            <AdaptiveTrigger MinWindowWidth="0"/>
                        </VisualState.StateTriggers>
                        <VisualState.Setters>
                            <Setter Target="OptionsPresenter.(Grid.Row)" Value="1"/>
                            <Setter Target="OptionsPresenter.(Grid.Column)" Value="0"/>
                            <Setter Target="OptionsPresenter.(Grid.ColumnSpan)" Value="2"/>
                            <Setter Target="OptionsPresenter.Margin" Value="0,24,0,0"/>
                            <Setter Target="OptionsPresenter.BorderThickness" Value="0,1,0,0"/>
                            <Setter Target="OptionsPresenter.HorizontalContentAlignment" Value="Left"/>
                        </VisualState.Setters>
                    </VisualState>
                </VisualStateGroup>
            </VisualStateManager.VisualStateGroups>
        </Grid>
    </UserControl>
    """
