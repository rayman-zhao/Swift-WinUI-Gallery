import Foundation

/// 模块默认隔离在主线程上，枚举 case 的默认参数却在非隔离上下文里求值，所以这个纯函数标 nonisolated。
nonisolated func themeBrush(_ name: String) -> String {
    "{ThemeResource \(name)}"
}

/// 色块，对应上游 ColorTile 控件的一项。name 和 explanation 是显示的文字，brush 是复制按钮放进剪贴板的画刷名。
/// column / row 是它在网格里的位置；background、foreground、backdrop 原样写进 XAML 属性（主题画刷、颜色或背景类型的名字）。
struct ColorTile {
    init(
        _ name: String, _ brush: String, _ explanation: String = "", column: Int? = nil, row: Int? = nil,
        background: String? = nil, foreground: String? = nil, separator: Bool = true, backdrop: String? = nil,
        links: [(item: String, text: String)] = []
    ) {
        self.name = name
        self.brush = brush
        self.explanation = explanation
        self.column = column
        self.row = row
        // 背景默认就是 brush 这个画刷；brush 为空（叠在背景材质上的色块）时没有背景。
        self.background = background ?? (brush.isEmpty ? nil : themeBrush(brush))
        self.foreground = foreground
        self.separator = separator
        self.backdrop = backdrop
        self.links = links
    }

    let name: String
    let brush: String
    let explanation: String
    let column: Int?
    let row: Int?
    let background: String?
    let foreground: String?
    /// 色块右侧的细分隔线。
    let separator: Bool
    /// 色块底下垫的背景材质：Acrylic、Mica 或 MicaAlt。
    let backdrop: String?
    /// 色块下方补充说明里的链接：显示的文字和它指向的条目。
    let links: [(item: String, text: String)]
}

/// 分节里的一段：说明卡片（上游的 ColorPageExample）、一行色块，或者高对比度分节里的说明文字和主题名。
enum ColorBlock {
    case example(
        title: String, description: String, content: String, foreground: String? = nil,
        background: String = themeBrush("SolidBackgroundFillColorQuarternaryBrush")
    )
    case tiles(columns: Int, rows: Int? = nil, [ColorTile])
    case text(String)
    case heading(String)
}

struct ColorSection {
    let title: String
    var intro: String? = nil
    let blocks: [ColorBlock]
}

/// 颜色页的六个分节，顺序同页面的页签。卡片标题、色块名称和说明是上游页面里的文字。
let colorSections = [
    ColorSection(
        title: "Text",
        blocks: [
            .example(
                title: "Text",
                description: "For UI labels and static text.",
                content: #"<TextBlock FontSize="42" FontWeight="SemiBold" Text="Aa" />"#,
            ),
            .tiles(
                columns: 4,
                [
                    ColorTile(
                        "Text / Primary", "TextFillColorPrimaryBrush", "Rest or Hover", foreground: themeBrush("TextOnAccentFillColorPrimaryBrush"),
                        separator: false),
                    ColorTile(
                        "Text / Secondary", "TextFillColorSecondaryBrush", "Rest or Hover", column: 1,
                        foreground: themeBrush("TextOnAccentFillColorPrimaryBrush"), separator: false),
                    ColorTile(
                        "Text / Tertiary", "TextFillColorTertiaryBrush", "Pressed only (not accessible)", column: 2,
                        foreground: themeBrush("TextOnAccentFillColorPrimaryBrush"), separator: false),
                    ColorTile(
                        "Text / Disabled", "TextFillColorDisabledBrush", "Disabled only (not accessible)", column: 3,
                        foreground: themeBrush("TextFillColorPrimaryBrush"), separator: false),
                ]),
            .example(
                title: "Accent Text",
                description: "Recommended for links.",
                content: #"<TextBlock FontSize="42" FontWeight="SemiBold" Foreground="{ThemeResource AccentTextFillColorPrimaryBrush}" Text="Aa" />"#,
            ),
            .tiles(
                columns: 4,
                [
                    ColorTile(
                        "Accent Text / Primary", "AccentTextFillColorPrimaryBrush", "Rest or Hover",
                        foreground: themeBrush("TextOnAccentFillColorPrimaryBrush"), separator: false),
                    ColorTile(
                        "Accent Text / Secondary", "AccentTextFillColorSecondaryBrush", "Rest or Hover", column: 1,
                        foreground: themeBrush("TextOnAccentFillColorPrimaryBrush"), separator: false),
                    ColorTile(
                        "Accent Text / Tertiary", "AccentTextFillColorTertiaryBrush", "Pressed only (not accessible)", column: 2,
                        foreground: themeBrush("TextOnAccentFillColorPrimaryBrush"), separator: false),
                    ColorTile(
                        "Accent Text / Disabled", "AccentTextFillColorDisabledBrush", "Disabled only (not accessible)", column: 3,
                        foreground: themeBrush("TextFillColorPrimaryBrush"), separator: false),
                ]),
            .example(
                title: "Text On Accent",
                description: "Used for text on accent colored controls or fills.",
                content: #"<TextBlock FontSize="42" FontWeight="SemiBold" Foreground="{ThemeResource TextOnAccentFillColorPrimaryBrush}" Text="Aa" />"#,
                foreground: themeBrush("TextOnAccentFillColorPrimaryBrush"),
                background: themeBrush("AccentFillColorDefaultBrush"),
            ),
            .tiles(
                columns: 2,
                [
                    ColorTile(
                        "Text on Accent / Primary", "TextOnAccentFillColorPrimaryBrush", "Rest or Hover", foreground: themeBrush("TextFillColorPrimaryBrush")),
                    ColorTile(
                        "Text on Accent / Secondary", "TextOnAccentFillColorSecondaryBrush", "Pressed only (not accessible)", column: 2,
                        foreground: themeBrush("TextFillColorPrimaryBrush"), separator: false),
                ]),
            .tiles(
                columns: 2,
                [
                    ColorTile("Text on Accent / Disabled", "TextOnAccentFillColorDisabledBrush", "Disabled only (not accessible)", foreground: "Black"),
                    ColorTile(
                        "Text on Accent / Selected Text", "TextOnAccentFillColorSelectedTextBrush", "For highlighted text in text entry experiences",
                        column: 2, foreground: "Black", separator: false),
                ]),
        ]),
    ColorSection(
        title: "Fill",
        blocks: [
            .example(
                title: "Control Fill",
                description: "Fill used for standard controls.",
                content: #"<Button Content="Text" />"#,
            ),
            .tiles(
                columns: 4,
                [
                    ColorTile("Control / Default", "ControlFillColorDefaultBrush", "Rest"),
                    ColorTile("Control / Secondary", "ControlFillColorSecondaryBrush", "Hover", column: 1),
                    ColorTile("Control / Tertiary", "ControlFillColorTertiaryBrush", "Pressed", column: 2),
                    ColorTile("Control / Quartenary", "ControlFillColorQuarternaryBrush", "Rest (Pill Button control)", column: 3, separator: false),
                ]),
            .tiles(
                columns: 3,
                [
                    ColorTile("Control / Disabled", "ControlFillColorDisabledBrush", "Disabled", column: 0),
                    ColorTile("Control / Transparent", "ControlFillColorTransparentBrush", "Rest", column: 1),
                    ColorTile("Control / Input Active", "ControlFillColorInputActiveBrush", "Active/focused text input fields", column: 2, separator: false),
                ]),
            .example(
                title: "Control Alt Fill",
                description: "Fill used for the 'off' states of toggle controls.",
                content: #"<ToggleSwitch OffContent="" OnContent="" />"#,
            ),
            .tiles(
                columns: 3,
                [
                    ColorTile("Control Alt / Transparent", "ControlAltFillColorTransparentBrush"),
                    ColorTile("Control Alt / Secondary", "ControlAltFillColorSecondaryBrush", "Rest", column: 1),
                    ColorTile("Control Alt / Tertiary", "ControlAltFillColorTertiaryBrush", "Hover", column: 2, separator: false),
                ]),
            .tiles(
                columns: 2,
                [
                    ColorTile("Control Alt / Quarternary", "ControlAltFillColorQuarternaryBrush", "Pressed"),
                    ColorTile("Control Alt / Disabled", "ControlAltFillColorDisabledBrush", "Disabled", column: 1, separator: false),
                ]),
            .example(
                title: "Neutral Solid",
                description: "Fills used for Sliders thumb control to cover the track beneath it.",
                content: #"<Slider MinWidth="240" Maximum="100" Value="40" />"#,
            ),
            .tiles(
                columns: 1,
                [
                    ColorTile("Control Solid / Default", "ControlSolidFillColorDefaultBrush", "Rest", separator: false)
                ]),
            .example(
                title: "Neutral Strong",
                description: "Used for controls that must meet contrast ratio requirements of 3:1.",
                content: #"<ScrollBar Width="200" Height="20" IndicatorMode="MouseIndicator" Orientation="Horizontal" Visibility="Visible" />"#,
            ),
            .tiles(
                columns: 2,
                [
                    ColorTile(
                        "Control Strong / Default", "ControlStrongFillColorDefaultBrush", "Rest or hover", foreground: themeBrush("TextFillColorInverseBrush")),
                    ColorTile(
                        "Control Strong / Disabled", "ControlStrongFillColorDisabledBrush", "Disabled only (not accessible)", column: 2,
                        foreground: themeBrush("TextFillColorPrimary"), separator: false),
                ]),
            .example(
                title: "Subtle Fill",
                description: "Used for list items and fills that are transparent at rest and appear upon interaction.",
                content: #"""
                            <StackPanel Orientation="Vertical">
                                <Grid Padding="8">
                                    <TextBlock Text="Rest" />
                                </Grid>
                                <Grid
                                    MinWidth="120"
                                    Padding="12"
                                    Background="{ThemeResource SubtleFillColorSecondaryBrush}"
                                    CornerRadius="{StaticResource ControlCornerRadius}">
                                    <TextBlock Text="Hover" />
                                </Grid>
                            </StackPanel>
                    """#,
            ),
            .tiles(
                columns: 4,
                [
                    ColorTile("Subtle / Transparent ", "SubtleFillColorTransparentBrush", "Rest", foreground: themeBrush("TextFillColorPrimary")),
                    ColorTile("Subtle / Secondary", "SubtleFillColorSecondaryBrush", "Hover", column: 1, foreground: themeBrush("TextFillColorPrimary")),
                    ColorTile("Subtle / Tertiary ", "SubtleFillColorTertiaryBrush", "Pressed", column: 2, foreground: themeBrush("TextFillColorPrimary")),
                    ColorTile(
                        "Subtle / Disabled", "SubtleFillColorDisabledBrush", "Disabled only (not accessible)", column: 3,
                        foreground: themeBrush("TextFillColorPrimary"), separator: false),
                ]),
            .example(
                title: "Control On Image Fill",
                description: "Used for controls living on top of imagery.",
                content: #"""
                            <Grid CornerRadius="{StaticResource ControlCornerRadius}">
                                <Image Name="ValleyImage" MaxHeight="150" />
                                <Border
                                    Width="20"
                                    Height="20"
                                    Margin="8"
                                    HorizontalAlignment="Right"
                                    VerticalAlignment="Top"
                                    Background="{ThemeResource ControlOnImageFillColorDefaultBrush}"
                                    BorderBrush="{ThemeResource ControlStrongStrokeColorDefaultBrush}"
                                    BorderThickness="1"
                                    CornerRadius="{StaticResource ControlCornerRadius}" />
                            </Grid>
                    """#,
            ),
            .tiles(
                columns: 4,
                [
                    ColorTile("Control On Image Fill Default", "ControlOnImageFillColorDefaultBrush", "Rest", foreground: themeBrush("TextFillColorPrimary")),
                    ColorTile(
                        "Control On Image Fill Secondary", "ControlOnImageFillColorSecondaryBrush", "Hover", column: 1,
                        foreground: themeBrush("TextFillColorPrimary")),
                    ColorTile(
                        "Control On Image Fill Tertiary", "ControlOnImageFillColorTertiaryBrush", "Pressed", column: 2,
                        foreground: themeBrush("TextFillColorPrimary")),
                    ColorTile(
                        "Control On Image Fill Disabled", "ControlOnImageFillColorDisabledBrush", "Disabled only (not accessible)", column: 3,
                        foreground: themeBrush("TextFillColorPrimary"), separator: false),
                ]),
            .example(
                title: "Accent Fill",
                description: "Used for accent fills on controls.",
                content: #"<StackPanel> <Button Content="Text" Style="{StaticResource AccentButtonStyle}" /> </StackPanel>"#,
            ),
            .tiles(
                columns: 3,
                [
                    ColorTile(
                        "Accent / Default", "AccentFillColorDefaultBrush", "Rest", foreground: themeBrush("TextOnAccentFillColorDefaultBrush"),
                        separator: false),
                    ColorTile(
                        "Accent / Secondary", "AccentFillColorSecondaryBrush", "Hover", column: 1, foreground: themeBrush("TextOnAccentFillColorDefaultBrush"),
                        separator: false),
                    ColorTile(
                        "Accent / Tertiary", "AccentFillColorTertiaryBrush", "Pressed", column: 2, foreground: themeBrush("TextOnAccentFillColorDefaultBrush"),
                        separator: false),
                ]),
            .tiles(
                columns: 2,
                [
                    ColorTile("Accent / Disabled", "AccentFillColorDisabledBrush", "Disabled", separator: false),
                    ColorTile(
                        "Accent / Selected Text Background", "AccentFillColorSelectedTextBackgroundBrush", "Highighted/selected text background",
                        column: 1, foreground: themeBrush("TextOnAccentFillColorDefaultBrush"), separator: false),
                ]),
        ]),
    ColorSection(
        title: "Stroke",
        blocks: [
            .example(
                title: "Card Stroke",
                description: "Used for card and layer colors.",
                content: #"""
                            <Grid
                                Width="60"
                                Height="48"
                                Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                                BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                                CornerRadius="{StaticResource ControlCornerRadius}" />
                    """#,
            ),
            .tiles(
                columns: 2,
                [
                    ColorTile("Card Stroke / Default", "CardStrokeColorDefaultBrush", "Card layer and strokes"),
                    ColorTile(
                        "Card Stroke / Default Solid", "CardStrokeColorDefaultSolidBrush",
                        "Solid equivalent of Card Stroke / Default. Used in command bar for expanded states", column: 1, separator: false),
                ]),
            .example(
                title: "Control Elevation (gradient strokes)",
                description: "Used for standard control strokes and stroke states.",
                content: #"<Button Content="Text" />"#,
            ),
            .tiles(
                columns: 3,
                [
                    ColorTile("Control / Border", "ControlElevationBorderBrush", "Rest"),
                    ColorTile("Circle / Border", "CircleElevationBorderBrush", "Rest", column: 1),
                    ColorTile("Text Control / Border", "TextControlElevationBorderBrush", "Rest", column: 2, separator: false),
                ]),
            .tiles(
                columns: 2,
                [
                    ColorTile("Text Control / Border Focused", "TextControlElevationBorderFocusedBrush", "Active text fields", column: 0),
                    ColorTile("Accent Control / Border", "AccentControlElevationBorderBrush", "Rest", column: 1, separator: false),
                ]),
            .example(
                title: "Control Stroke",
                description: "Used for gradient stops in elevation borders, and for control states.",
                content: #"<Button Content="Text" />"#,
            ),
            .tiles(
                columns: 4,
                [
                    ColorTile("Control Stroke / Default", "ControlStrokeColorDefaultBrush", "Used in Control Elevation Brushes. Pressed or Disabled"),
                    ColorTile("Control Stroke / Secondary", "ControlStrokeColorSecondaryBrush", "Used in Control Elevation Brushes", column: 1),
                    ColorTile(
                        "Control Stroke / On Accent Default", "ControlStrokeColorOnAccentDefaultBrush",
                        "Used in Control Elevation Brushes. Pressed or Disabled", column: 2),
                    ColorTile(
                        "Control Stroke / On Accent Secondary", "ControlStrokeColorOnAccentSecondaryBrush", "Used in Control Elevation Brushes", column: 3,
                        separator: false),
                ]),
            .tiles(
                columns: 3,
                [
                    ColorTile(
                        "Control Stroke / On Accent Tertiary", "ControlStrokeColorOnAccentTertiaryBrush", "Linework on Accent controls, ie: dividers",
                        column: 0),
                    ColorTile("Control Stroke / On Accent Disabled", "ControlStrokeColorOnAccentDisabledBrush", "Disabled", column: 1),
                    ColorTile(
                        "Control Stroke / For Strong Fill When On Image", "ControlStrokeColorForStrongFillWhenOnImageBrush",
                        "When used with a 'strong' fill color, ensures a 3:1 contrast on any background", column: 2, separator: false),
                ]),
            .example(
                title: "Control Strong Stroke",
                description: "Used for control strokes that must meet contrast ratio requirements of 3:1.",
                content: #"<ToggleSwitch MinWidth="40" MaxWidth="40" OffContent="" OnContent="" />"#,
            ),
            .tiles(
                columns: 2,
                [
                    ColorTile(
                        "Control Strong Stroke / Default", "ControlStrongStrokeColorDefaultBrush", "3:1 control border",
                        foreground: themeBrush("TextFillColorInverseBrush")),
                    ColorTile("Control Strong Stroke / Disabled", "ControlStrongStrokeColorDisabledBrush", "Disabled", column: 2, separator: false),
                ]),
            .example(
                title: "Surface Stroke",
                description: "Used for strokes on background surfaces, ie: flyouts, windows, dialogs.",
                content: #"""
                            <Grid
                                Width="120"
                                Height="40"
                                Background="{ThemeResource AcrylicBackgroundFillColorBaseBrush}"
                                BorderBrush="{ThemeResource SurfaceStrokeColorDefaultBrush}"
                                BorderThickness="1"
                                CornerRadius="{StaticResource OverlayCornerRadius}" />
                    """#,
            ),
            .tiles(
                columns: 2,
                [
                    ColorTile("Surface Stroke / Default", "SurfaceStrokeColorDefaultBrush", "Window and dialog borders, theme inverse"),
                    ColorTile("Surface Stroke / Flyout", "SurfaceStrokeColorFlyoutBrush", "Control flyouts, always dark", column: 2, separator: false),
                ]),
            .example(
                title: "Divider Stroke",
                description: "Used for divider and graphic lines.",
                content: #"""
                            <Grid
                                Width="120"
                                Height="40"
                                Background="{ThemeResource AcrylicBackgroundFillColorBaseBrush}"
                                BorderBrush="{ThemeResource SurfaceStrokeColorDefaultBrush}"
                                BorderThickness="1"
                                CornerRadius="{StaticResource OverlayCornerRadius}">
                                <Border
                                    Width="1"
                                    HorizontalAlignment="Center"
                                    VerticalAlignment="Stretch"
                                    BorderBrush="{ThemeResource DividerStrokeColorDefaultBrush}"
                                    BorderThickness="1" />
                            </Grid>
                    """#,
            ),
            .tiles(
                columns: 1,
                [
                    ColorTile(
                        "Divider Stroke / Default", "DividerStrokeColorDefaultBrush", "Content dividers", foreground: themeBrush("TextFillColorPrimary"),
                        separator: false)
                ]),
            .example(
                title: "Focus Stroke",
                description: "Used for divider and graphic lines. Theme inverse; dark in light theme and light in dark theme.",
                content: #"""
                            <Grid
                                BorderBrush="{ThemeResource FocusStrokeColorOuterBrush}"
                                BorderThickness="2"
                                CornerRadius="10">
                                <Grid
                                    BorderBrush="{ThemeResource FocusStrokeColorInnerBrush}"
                                    BorderThickness="2"
                                    CornerRadius="9">
                                    <Grid
                                        Width="120"
                                        Height="40"
                                        BorderBrush="{ThemeResource SurfaceStrokeColorDefaultBrush}"
                                        BorderThickness="1"
                                        CornerRadius="{StaticResource OverlayCornerRadius}">
                                        <TextBlock
                                            HorizontalAlignment="Center"
                                            VerticalAlignment="Center"
                                            Text="Text" />
                                    </Grid>
                                </Grid>
                            </Grid>
                    """#,
            ),
            .tiles(
                columns: 2,
                [
                    ColorTile("Focus / Outer", "FocusStrokeColorOuterBrush", "Outer stroke color", foreground: themeBrush("TextFillColorInverseBrush")),
                    ColorTile("Focus / Inner", "FocusStrokeColorInnerBrush", "Inner stroke color", column: 1, separator: false),
                ]),
        ]),
    ColorSection(
        title: "Background",
        blocks: [
            .example(
                title: "Card Background",
                description: "Used to create 'cards' - content blocks that live on page and layer backgrounds.",
                content: #"""
                            <Border
                                Width="60"
                                Height="30"
                                Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                                BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                                BorderThickness="1"
                                CornerRadius="{StaticResource ControlCornerRadius}" />
                    """#,
            ),
            .tiles(
                columns: 3,
                [
                    ColorTile("Card Background / Default", "CardBackgroundFillColorDefaultBrush", "Default card color"),
                    ColorTile("Card Background / Secondary", "CardBackgroundFillColorSecondaryBrush", "Alternate card color: slightly darker", column: 1),
                    ColorTile(
                        "Card Background / Tertiary", "CardBackgroundFillColorTertiaryBrush", "Default card hover and pressed color", column: 2,
                        separator: false),
                ]),
            .example(
                title: "Smoke Background",
                description: "Used over windows and desktop to block them out as inaccessible.",
                content: #"""
                            <Grid
                                Width="120"
                                Height="40"
                                Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                                BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                                BorderThickness="1"
                                CornerRadius="{StaticResource OverlayCornerRadius}" />
                    """#,
                background: themeBrush("SmokeFillColorDefaultBrush"),
            ),
            .tiles(
                columns: 1,
                [
                    ColorTile("Smoke / Default", "SmokeFillColorDefaultBrush", "Dims the background behind dialogs", separator: false)
                ]),
            .example(
                title: "Layer",
                description: "Used on background colors of any material to create layering.",
                content: #"""
                            <Grid
                                Width="120"
                                Height="40"
                                Background="{ThemeResource AcrylicBackgroundFillColorBaseBrush}"
                                BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                                BorderThickness="1"
                                CornerRadius="{StaticResource OverlayCornerRadius}">
                                <Grid
                                    Width="90"
                                    HorizontalAlignment="Right"
                                    Background="{ThemeResource LayerFillColorDefaultBrush}"
                                    BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                                    BorderThickness="1,0,0,0" />
                            </Grid>
                    """#,
            ),
            .tiles(
                columns: 2,
                [
                    ColorTile("Layer / Default", "LayerFillColorDefaultBrush", "Content layer color"),
                    ColorTile("Layer / Alt", "LayerFillColorAltBrush", "Alternate content layer color", column: 1, separator: false),
                ]),
            .example(
                title: "Layer on Acrylic",
                description: "Used on background colors of any material to create layering.",
                content: #"""
                            <Grid
                                Width="120"
                                Height="40"
                                BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                                BorderThickness="1"
                                CornerRadius="{StaticResource OverlayCornerRadius}">
                                <SystemBackdropElement CornerRadius="8">
                                    <SystemBackdropElement.SystemBackdrop>
                                        <DesktopAcrylicBackdrop />
                                    </SystemBackdropElement.SystemBackdrop>
                                </SystemBackdropElement>
                                <Grid
                                    Width="90"
                                    HorizontalAlignment="Right"
                                    Background="{ThemeResource LayerOnAcrylicFillColorDefaultBrush}"
                                    BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                                    BorderThickness="1,0,0,0" />
                            </Grid>
                    """#,
            ),
            .tiles(
                columns: 1,
                [
                    ColorTile(
                        "Layer On Acrylic / Default", "LayerOnAcrylicFillColorDefaultBrush", "Content layer color on acrylic surfaces", separator: false,
                        backdrop: "Acrylic")
                ]),
            .example(
                title: "Layer on Mica Base Alt",
                description: "Used for fills on Tab control.",
                content: #"""
                            <Grid>
                                <SystemBackdropElement CornerRadius="8">
                                    <SystemBackdropElement.SystemBackdrop>
                                        <MicaBackdrop Kind="BaseAlt" />
                                    </SystemBackdropElement.SystemBackdrop>
                                </SystemBackdropElement>
                                <TabViewItem
                                    Width="150"
                                    Height="30"
                                    Margin="8"
                                    BorderBrush="{ThemeResource ControlStrokeColorSecondaryBrush}"
                                    BorderThickness="1"
                                    Header="Text" />
                            </Grid>
                    """#,
            ),
            .tiles(
                columns: 2,
                [
                    ColorTile(
                        "Layer On Mica Base Alt / Default", "LayerOnMicaBaseAltFillColorDefaultBrush", "Active Tab Rest, Content layer",
                        foreground: themeBrush("TextFillColorPrimary"), backdrop: "MicaAlt"),
                    ColorTile(
                        "Layer On Mica Base Alt / Tertiary", "LayerOnMicaBaseAltFillColorTertiaryBrush", "Active Tab Drag", column: 1,
                        foreground: themeBrush("TextFillColorPrimary"), separator: false, backdrop: "MicaAlt"),
                ]),
            .tiles(
                columns: 2,
                [
                    ColorTile(
                        "Layer On Mica Base Alt / Transparent", "LayerOnMicaBaseAltFillColorTransparentBrush", "Inactive Tab Rest",
                        foreground: themeBrush("TextFillColorPrimary"), backdrop: "MicaAlt"),
                    ColorTile(
                        "Layer On Mica Base Alt / Secondary", "LayerOnMicaBaseAltFillColorSecondaryBrush", "Inactive Tab Hover", column: 1,
                        foreground: themeBrush("TextFillColorPrimary"), separator: false, backdrop: "MicaAlt"),
                ]),
            // TODO: 上游的色块用的是应用资源 GalleryBackgroundBrush，高对比度下是系统窗口色；这里取它在浅色和深色主题下的值。
            .example(
                title: "Solid Background",
                description: "Solid background colors to place layers, cards or controls on.",
                content: #"""
                            <Border
                                Width="120"
                                Height="40"
                                Background="{ThemeResource SolidBackgroundFillColorBaseBrush}"
                                BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                                BorderThickness="1"
                                CornerRadius="{StaticResource ControlCornerRadius}" />
                    """#,
            ),
            .tiles(
                columns: 4,
                [
                    ColorTile(
                        "Solid Background / Base", "SolidBackgroundFillColorBaseBrush", "Used for the bottom most layer of an experience",
                        foreground: themeBrush("TextFillColorPrimary")),
                    ColorTile(
                        "Solid Background / Base Alt", "SolidBackgroundFillColorBaseAltBrush", "Used for the bottom most layer of an experience",
                        column: 1, foreground: themeBrush("TextFillColorPrimary")),
                    ColorTile(
                        "Solid Background / Secondary", "SolidBackgroundFillColorSecondaryBrush",
                        "Alternate base color for those who need a darker background color", column: 2, foreground: themeBrush("TextFillColorPrimary")),
                    ColorTile(
                        "Solid Background / Tertiary", "SolidBackgroundFillColorTertiaryBrush", "Content layer color", column: 3,
                        foreground: themeBrush("TextFillColorPrimary"), separator: false),
                ]),
            .tiles(
                columns: 3,
                [
                    ColorTile(
                        "Solid Background / Quarternary", "SolidBackgroundFillColorQuarternaryBrush", "Alt content layer color",
                        foreground: themeBrush("TextFillColorPrimary")),
                    ColorTile(
                        "Solid Background / Quinary", "SolidBackgroundFillColorQuinaryBrush", "Used for solid default card colors", column: 1,
                        foreground: themeBrush("TextFillColorPrimary")),
                    ColorTile(
                        "Solid Background / Senary", "SolidBackgroundFillColorSenaryBrush", "Used for solid default card colors", column: 2,
                        foreground: themeBrush("TextFillColorPrimary"), separator: false),
                ]),
            .example(
                title: "Mica Background",
                description: "Mica background colors to place layers, cards, or controls on.",
                content: #"""
                            <Grid
                                Width="120"
                                Height="40"
                                Background="{ThemeResource AcrylicBackgroundFillColorBaseBrush}"
                                BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                                BorderThickness="1"
                                CornerRadius="{StaticResource OverlayCornerRadius}">
                                <SystemBackdropElement CornerRadius="8">
                                    <SystemBackdropElement.SystemBackdrop>
                                        <MicaBackdrop Kind="Base" />
                                    </SystemBackdropElement.SystemBackdrop>
                                </SystemBackdropElement>
                            </Grid>
                    """#,
            ),
            .tiles(
                columns: 2,
                [
                    ColorTile(
                        "Mica Background / Base", "", "Used for the bottom most layer of an experience", backdrop: "Mica",
                        links: [(item: "SystemBackdrops", text: "SystemBackdrop"), (item: "SystemBackdropElement", text: "SystemBackdropElement")]),
                    ColorTile(
                        "Mica Background / Base Alt", "", "Default tab band background color", column: 1, separator: false, backdrop: "MicaAlt",
                        links: [(item: "SystemBackdrops", text: "SystemBackdrop"), (item: "SystemBackdropElement", text: "SystemBackdropElement")]),
                ]),
            .example(
                title: "Acrylic Background",
                description: "Acrylic background colors to place layers, cards, or controls on.",
                content: #"""
                            <Grid
                                Width="120"
                                Height="40"
                                Background="{ThemeResource AcrylicBackgroundFillColorBaseBrush}"
                                BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                                BorderThickness="1"
                                CornerRadius="{StaticResource OverlayCornerRadius}" />
                    """#,
            ),
            .tiles(
                columns: 2,
                [
                    ColorTile(
                        "Acrylic Background / Base", "AcrylicBackgroundFillColorBaseBrush",
                        "Used for the bottom most layer of an acrylic surface only when the surface will use layers", backdrop: "Acrylic"),
                    ColorTile(
                        "Acrylic Background / Default", "AcrylicBackgroundFillColorDefaultBrush",
                        "Default acrylic recipe used for control flyouts and surfaces that live with in the context of an app", column: 1, separator: false,
                        backdrop: "Acrylic"),
                ]),
            .example(
                title: "Accent Acrylic Background",
                description: "Acrylic background colors to place layers, cards, or controls on.",
                content: #"""
                            <Grid
                                Width="120"
                                Height="40"
                                Background="{ThemeResource AccentAcrylicBackgroundFillColorBaseBrush}"
                                BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                                BorderThickness="1"
                                CornerRadius="{StaticResource OverlayCornerRadius}" />
                    """#,
            ),
            .tiles(
                columns: 2,
                [
                    ColorTile(
                        "Accent Acrylic Background / Base", "AccentAcrylicBackgroundFillColorBaseBrush",
                        "Used for the bottom most layer of an acrylic surface only when the surface will use layers"),
                    ColorTile(
                        "Accent Acrylic Background / Default", "AccentAcrylicBackgroundFillColorDefaultBrush",
                        "Default acrylic recipe used for control flyouts and surfaces that live with in the context of an app", column: 1, separator: false),
                ]),
        ]),
    ColorSection(
        title: "Signal",
        blocks: [
            .example(
                title: "System",
                description: "Used for accent fills on controls.",
                content: #"""
                            <InfoBar
                                Title="Title"
                                IsClosable="False"
                                IsOpen="True"
                                Message="This is body text. Windows 11 is faster and more intuitive."
                                Severity="Error" />
                    """#,
            ),
            .tiles(
                columns: 3,
                [
                    ColorTile(
                        "System / Success", "SystemFillColorSuccessBrush", "Badge", foreground: themeBrush("TextFillColorInverseBrush"), separator: false),
                    ColorTile(
                        "System / Caution", "SystemFillColorCautionBrush", "Badge", column: 1, foreground: themeBrush("TextFillColorInverseBrush"),
                        separator: false),
                    ColorTile(
                        "System / Critical", "SystemFillColorCriticalBrush", "Badge", column: 2, foreground: themeBrush("TextFillColorInverseBrush"),
                        separator: false),
                ]),
            .tiles(
                columns: 3,
                [
                    ColorTile("System / Success Background", "SystemFillColorSuccessBackgroundBrush", "Infobar Background", column: 0, separator: false),
                    ColorTile("System / Caution Background", "SystemFillColorCautionBackgroundBrush", "Infobar Background", column: 1, separator: false),
                    ColorTile("System / Critical Background", "SystemFillColorCriticalBackgroundBrush", "Infobar Background", column: 2, separator: false),
                ]),
            .tiles(
                columns: 3,
                [
                    ColorTile(
                        "System / Attention", "SystemFillColorAttentionBrush", "Badge", foreground: themeBrush("TextFillColorInverseBrush"), separator: false),
                    ColorTile("System / Neutral", "SystemFillColorNeutralBrush", "Badge", column: 1, foreground: themeBrush("TextFillColorInverseBrush")),
                    ColorTile(
                        "System / Solid Neutral", "SystemFillColorSolidNeutralBrush", "Neutral badges over content", column: 2,
                        foreground: themeBrush("TextFillColorInverseBrush"), separator: false),
                ]),
            .tiles(
                columns: 3,
                [
                    ColorTile("System / Attention Background", "SystemFillColorAttentionBackgroundBrush", "Infobar Background"),
                    ColorTile("System / Neutral Background", "SystemFillColorNeutralBackgroundBrush", "Infobar Background", column: 1),
                    ColorTile(
                        "System / Solid Neutral Background", "SystemFillColorSolidNeutralBackgroundBrush", "Neutral badges over content", column: 2,
                        separator: false),
                ]),
            .tiles(
                columns: 1,
                [
                    ColorTile("System / Solid Attention Background", "SystemFillColorSolidAttentionBackgroundBrush", column: 2, separator: false)
                ]),
        ]),
    ColorSection(
        title: "HighContrast",
        intro:
            "Below are the default high contrast themes shown. The brush names are the same, and the OS will choose the right colors based on the selected theme.",
        blocks: [
            .heading("Aquatic"),
            .tiles(
                columns: 4, rows: 2,
                [
                    ColorTile(
                        "Window Text Color", "SystemColorWindowTextColor",
                        "Foreground / Text color for Headings, body copy, lists, placeholder text, app and window borders, any UI that can't be interacted with",
                        background: "#FFFFFF", foreground: "#202020", separator: false),
                    ColorTile(
                        "Window Color", "SystemColorWindowColor", "Background of pages, panes, popups, and windows", row: 1, background: "#202020",
                        foreground: "#FFFFFF", separator: false),
                    ColorTile(
                        "Highlight Text Color", "SystemColorHighlightTextColor",
                        "Foreground color for text or UI that is selected, interacted with (hover, pressed), or in progress", column: 1, background: "#263B50",
                        foreground: "#8EE3F0", separator: false),
                    ColorTile(
                        "Highlight Color", "SystemColorHighlightColor",
                        "Background or accent color for UI that is selected, interacted with (hover, pressed), or in progress", column: 1, row: 1,
                        background: "#8EE3F0", foreground: "#263B50", separator: false),
                    ColorTile(
                        "Button Text Color", "SystemColorButtonTextColor", "Foreground color for buttons and any UI that can be interacted with",
                        column: 2, background: "#FFFFFF", foreground: "#202020", separator: false),
                    ColorTile(
                        "Button Face Color", "SystemColorButtonFaceColor", "Background color for buttons and any UI that can be interacted with",
                        column: 2, row: 1, background: "#202020", foreground: "#FFFFFF", separator: false),
                    ColorTile(
                        "Hotlight Color", "SystemColorHotlightColor", "Foreground / Text color for hyperlink text", column: 3, background: "#75E9FC",
                        foreground: "#202020", separator: false),
                    ColorTile(
                        "Gray Text Color / Disabled", "SystemColorGrayTextColor", "Foreground / Text color for Inactive (disabled) UI", column: 3, row: 1,
                        background: "#A6A6A6", foreground: "#FFFFFF", separator: false),
                ]),
            .heading("Desert"),
            .tiles(
                columns: 4, rows: 2,
                [
                    ColorTile(
                        "Window Text Color", "SystemColorWindowTextColor",
                        "Foreground / Text color for Headings, body copy, lists, placeholder text, app and window borders, any UI that can't be interacted with",
                        background: "#3D3D3D", foreground: "#FFFAEF", separator: false),
                    ColorTile(
                        "Window Color", "SystemColorWindowColor", "Background of pages, panes, popups, and windows", row: 1, background: "#FFFAEF",
                        foreground: "#3D3D3D", separator: false),
                    ColorTile(
                        "Highlight Text Color", "SystemColorHighlightTextColor",
                        "Foreground color for text or UI that is selected, interacted with (hover, pressed), or in progress", column: 1, background: "#FFF5E3",
                        foreground: "#903909", separator: false),
                    ColorTile(
                        "Highlight Color", "SystemColorHighlightColor",
                        "Background or accent color for UI that is selected, interacted with (hover, pressed), or in progress", column: 1, row: 1,
                        background: "#903909", foreground: "#FFF5E3", separator: false),
                    ColorTile(
                        "Button Text Color", "SystemColorButtonTextColor", "Foreground color for buttons and any UI that can be interacted with",
                        column: 2, background: "#202020", foreground: "#FFFAEF", separator: false),
                    ColorTile(
                        "Button Face Color", "SystemColorButtonFaceColor", "Background color for buttons and any UI that can be interacted with",
                        column: 2, row: 1, background: "#FFFAEF", foreground: "#202020", separator: false),
                    ColorTile(
                        "Hotlight Color", "SystemColorHotlightColor", "Foreground / Text color for hyperlink text", column: 3, background: "#1C5E75",
                        foreground: "#FFFAEF", separator: false),
                    ColorTile(
                        "Gray Text Color / Disabled", "SystemColorGrayTextColor", "Foreground / Text color for Inactive (disabled) UI", column: 3, row: 1,
                        background: "#676767", foreground: "#FFFAEF", separator: false),
                ]),
            .heading("Dusk"),
            .tiles(
                columns: 4, rows: 2,
                [
                    ColorTile(
                        "Window Text Color", "SystemColorWindowTextColor",
                        "Foreground / Text color for Headings, body copy, lists, placeholder text, app and window borders, any UI that can't be interacted with",
                        background: "#FFFFFF", foreground: "#2D3236", separator: false),
                    ColorTile(
                        "Window Color", "SystemColorWindowColor", "Background of pages, panes, popups, and windows", row: 1, background: "#2D3236",
                        foreground: "#FFFFFF", separator: false),
                    ColorTile(
                        "Highlight Text Color", "SystemColorHighlightTextColor",
                        "Foreground color for text or UI that is selected, interacted with (hover, pressed), or in progress", column: 1, background: "#212D3B",
                        foreground: "#ABCFF2", separator: false),
                    ColorTile(
                        "Highlight Color", "SystemColorHighlightColor",
                        "Background or accent color for UI that is selected, interacted with (hover, pressed), or in progress", column: 1, row: 1,
                        background: "#ABCFF2", foreground: "#212D3B", separator: false),
                    ColorTile(
                        "Button Text Color", "SystemColorButtonTextColor", "Foreground color for buttons and any UI that can be interacted with",
                        column: 2, background: "#B6F6F0", foreground: "#2D3236", separator: false),
                    ColorTile(
                        "Button Face Color", "SystemColorButtonFaceColor", "Background color for buttons and any UI that can be interacted with",
                        column: 2, row: 1, background: "#2D3236", foreground: "#B6F6F0", separator: false),
                    ColorTile(
                        "Hotlight Color", "SystemColorHotlightColor", "Foreground / Text color for hyperlink text", column: 3, background: "#70EBDE",
                        foreground: "#202020", separator: false),
                    ColorTile(
                        "Gray Text Color / Disabled", "SystemColorGrayTextColor", "Foreground / Text color for Inactive (disabled) UI", column: 3, row: 1,
                        background: "#A6A6A6", foreground: "#FFFFFF", separator: false),
                ]),
            .heading("Night Sky"),
            .tiles(
                columns: 4, rows: 2,
                [
                    ColorTile(
                        "Window Text Color", "SystemColorWindowTextColor",
                        "Foreground / Text color for Headings, body copy, lists, placeholder text, app and window borders, any UI that can't be interacted with",
                        background: "#FFFFFF", foreground: "#000000", separator: false),
                    ColorTile(
                        "Window Color", "SystemColorWindowColor", "Background of pages, panes, popups, and windows", row: 1, background: "#000000",
                        foreground: "#FFFFFF", separator: false),
                    ColorTile(
                        "Highlight Text Color", "SystemColorHighlightTextColor",
                        "Foreground color for text or UI that is selected, interacted with (hover, pressed), or in progress", column: 1, background: "#2B2B2B",
                        foreground: "#D6B4FD", separator: false),
                    ColorTile(
                        "Highlight Color", "SystemColorHighlightColor",
                        "Background or accent color for UI that is selected, interacted with (hover, pressed), or in progress", column: 1, row: 1,
                        background: "#D6B4FD", foreground: "#2B2B2B", separator: false),
                    ColorTile(
                        "Button Text Color", "SystemColorButtonTextColor", "Foreground color for buttons and any UI that can be interacted with",
                        column: 2, background: "#FFEE32", foreground: "#000000", separator: false),
                    ColorTile(
                        "Button Face Color", "SystemColorButtonFaceColor", "Background color for buttons and any UI that can be interacted with",
                        column: 2, row: 1, background: "#000000", foreground: "#FFEE32", separator: false),
                    ColorTile(
                        "Hotlight Color", "SystemColorHotlightColor", "Foreground / Text color for hyperlink text", column: 3, background: "#8080FF",
                        foreground: "#FFFFFF", separator: false),
                    ColorTile(
                        "Gray Text Color / Disabled", "SystemColorGrayTextColor", "Foreground / Text color for Inactive (disabled) UI", column: 3, row: 1,
                        background: "#A6A6A6", foreground: "#000000", separator: false),
                ]),
        ]),
]
