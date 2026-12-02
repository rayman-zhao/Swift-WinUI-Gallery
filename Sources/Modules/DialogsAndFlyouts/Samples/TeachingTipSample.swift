import ControlsModule
import Foundation
import RsUI
import WinUI
import WindowsFoundation

/// TeachingTip 的示例，对应上游 Samples/TeachingTip/TeachingTipPage.xaml。上游用 x:Bind 设 Target，
/// XamlReader 里没有绑定，这里在代码里接。
enum TeachingTipSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            targeted(),
            nonTargeted(),
            hero(),
        ]
    }

    private static func targeted() -> ControlExample {
        ControlExample(
            header: tr("Show a targeted TeachingTip on a button."),
            xaml: """
                <Grid>
                    <Button Name="Target" Content="Show TeachingTip"/>
                    <TeachingTip Name="Tip" Title="This is the title" Subtitle="And this is the subtitle">
                        <TeachingTip.IconSource>
                            <SymbolIconSource Symbol="Refresh"/>
                        </TeachingTip.IconSource>
                    </TeachingTip>
                </Grid>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! Grid
                let button = try root.findName("Target") as! Button
                let tip = try root.findName("Tip") as! TeachingTip
                tip.target = button
                button.click.addHandler { _, _ in
                    tip.isOpen = true
                }
                """#,
            wire: { root in
                let button = try root.findName("Target") as! Button
                let tip = try root.findName("Tip") as! TeachingTip
                tip.target = button
                button.click.addHandler { _, _ in
                    tip.isOpen = true
                }
            })
    }

    private static func nonTargeted() -> ControlExample {
        ControlExample(
            header: tr("Show a non-targeted TeachingTip with buttons."),
            xaml: """
                <Grid>
                    <Button Name="Show" Content="Show TeachingTip"/>
                    <TeachingTip
                        Name="Tip"
                        Title="This is the title"
                        Subtitle="And this is the subtitle"
                        ActionButtonContent="Action button"
                        CloseButtonContent="Close button"
                        IsLightDismissEnabled="True"
                        PlacementMargin="20"
                        PreferredPlacement="Auto"/>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let button = try root.findName("Show") as! Button
                let tip = try root.findName("Tip") as! TeachingTip
                button.click.addHandler { _, _ in
                    tip.isOpen = true
                }
                """,
            wire: { root in
                let button = try root.findName("Show") as! Button
                let tip = try root.findName("Tip") as! TeachingTip
                button.click.addHandler { _, _ in
                    tip.isOpen = true
                }
            })
    }

    /// 主图同上游用 sunset.jpg；资源包不在 exe 目录下，ms-appx 寻址不到，在代码里从资源包加载。
    private static func hero() -> ControlExample {
        ControlExample(
            header: tr("Show a targeted TeachingTip with hero content on a button."),
            xaml: """
                <Grid>
                    <Button Name="Target" Content="Show TeachingTip"/>
                    <TeachingTip Name="Tip" Title="This is the title" Subtitle="And this is the subtitle" PreferredPlacement="Bottom">
                        <TeachingTip.HeroContent>
                            <Image Name="Sunset" AutomationProperties.Name="Sunset"/>
                        </TeachingTip.HeroContent>
                        <TeachingTip.Content>
                            <TextBlock Margin="0,16,0,0" Text="Description can go here" TextWrapping="WrapWholeWords"/>
                        </TeachingTip.Content>
                    </TeachingTip>
                </Grid>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! Grid
                let button = try root.findName("Target") as! Button
                let tip = try root.findName("Tip") as! TeachingTip
                let image = try root.findName("Sunset") as! Image
                let path = App.context.resourceBundle.path(forResource: "sunset", ofType: "jpg")!
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                image.source = source
                tip.target = button
                button.click.addHandler { _, _ in
                    tip.isOpen = true
                }
                """#,
            wire: { root in
                let button = try root.findName("Target") as! Button
                let tip = try root.findName("Tip") as! TeachingTip
                let image = try root.findName("Sunset") as! Image
                let path = App.context.resourceBundle.path(forResource: "sunset", ofType: "jpg")!
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                image.source = source
                tip.target = button
                button.click.addHandler { _, _ in
                    tip.isOpen = true
                }
            })
    }
}
