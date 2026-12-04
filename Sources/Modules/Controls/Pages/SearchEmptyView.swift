import RsUI
import WinUI
import WindowsFoundation

/// 搜索一个结果都没有时，RsUI 结果页显示的视图，对应上游 SearchResultsPage 的无结果面板：
/// 图片、未找到的提示、搜索提示和"查看全部示例"按钮。
func makeSearchEmptyView(query: String, context: WindowContext) -> UIElement {
    // 这个视图就是页面内容区的根；根元素自身的对齐值不起作用，居中的面板要包在一层 Grid 里。
    let root: Grid = App.context.requireXamlView(withString: emptyXAML, trTable: "ControlsModule")
    let image: Image = root.requireElement("NoResultsImage")
    let name = App.context.isThemeDark ? "NoResults.dark" : "NoResults.light"
    if let path = App.context.resourceBundle.path(forResource: name, ofType: "png") {
        let bitmap = BitmapImage()
        bitmap.uriSource = Uri(path)
        image.source = bitmap
    }
    let text: TextBlock = root.requireElement("NoResultsText")
    text.text = String(format: tr("No results found for “%@”"), query)
    let button: Button = root.requireElement("ViewAllButton")
    button.click.addHandler { [context] _, _ in
        context.open(controlsURL)
    }
    return root
}

private let emptyXAML = """
    <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
        <StackPanel VerticalAlignment="Center" Spacing="12">
            <Image Name="NoResultsImage" Height="160" HorizontalAlignment="Center"/>
            <TextBlock Name="NoResultsText" Style="{StaticResource TitleTextBlockStyle}" HorizontalAlignment="Center"/>
            <TextBlock Style="{StaticResource BodyTextBlockStyle}" Text="{x:Tr Try a different search term or browse the samples below.}"
                       HorizontalAlignment="Center" TextWrapping="Wrap" MaxWidth="500"/>
            <InfoBar Title="{x:Tr Search tips}" IsOpen="True" IsClosable="False" MaxWidth="500"
                     Foreground="{ThemeResource AccentTextFillColorPrimaryBrush}">
                <InfoBar.IconSource>
                    <FontIconSource Glyph="&#xEA80;"/>
                </InfoBar.IconSource>
                <InfoBar.Content>
                    <RichTextBlock Margin="0,-16,16,16" Foreground="{ThemeResource TextFillColorPrimaryBrush}">
                        <Paragraph>• {x:Tr Search by sample name, for example, Button.}</Paragraph>
                        <Paragraph>• {x:Tr Search by concept, for example, Data binding.}</Paragraph>
                        <Paragraph>• {x:Tr Search by keyword, for example, Animation.}</Paragraph>
                    </RichTextBlock>
                </InfoBar.Content>
            </InfoBar>
            <Button Name="ViewAllButton" Margin="0,12,0,0" Padding="15,9,15,10" HorizontalAlignment="Center"
                    Style="{StaticResource AccentButtonStyle}" CornerRadius="20"
                    AutomationProperties.Name="{x:Tr View all samples}">
                <StackPanel Orientation="Horizontal" Spacing="8" VerticalAlignment="Center">
                    <FontIcon FontSize="14" Glyph="&#xF0E2;" VerticalAlignment="Center"/>
                    <TextBlock Text="{x:Tr View all samples}" VerticalAlignment="Center"/>
                </StackPanel>
            </Button>
        </StackPanel>
    </Grid>
    """
