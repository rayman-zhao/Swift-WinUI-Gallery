import ControlsModule
import Foundation
import RsUI
import UWP
import WinUI
import WindowsFoundation

/// MapControl 的示例，对应上游 Samples/MapControl/MapControlPage.xaml。上游把说明文字和示意图直接放在页面里、示例之前，
/// 这里作为第一个示例块，没有标题。
enum MapControlSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: "",
                xaml: introXAML,
                wire: { root in
                    let source = BitmapImage()
                    source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "MapExample", ofType: "png")!).absoluteString)
                    (try root.findName("Example") as! Image).source = source
                }),
            pin(),
        ]
    }

    private static func pin() -> ControlExample {
        ControlExample(
            header: tr("Showing a pin on the map"),
            xaml: """
                <StackPanel Spacing="12">
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <PasswordBox
                            Name="MapToken"
                            MinWidth="200"
                            AutomationProperties.Name="Map service token"
                            PlaceholderText="Map service token"/>
                        <Button Name="SetToken" Content="Set token"/>
                    </StackPanel>
                    <MapControl
                        Name="Map1"
                        Height="400"
                        HorizontalAlignment="Stretch"
                        AutomationProperties.Name="Map"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let map = try root.findName("Map1") as! MapControl

                let centerPosition = BasicGeoposition(latitude: 0, longitude: 0, altitude: 0)
                map.center = Geopoint(centerPosition)
                map.zoomLevel = 1

                let position = BasicGeoposition(latitude: -30.034647, longitude: -51.217659, altitude: 0)
                let icon = MapIcon()
                icon.location = Geopoint(position)

                let landmarksLayer = MapElementsLayer()
                landmarksLayer.mapElements?.append(icon)
                map.layers?.append(landmarksLayer)

                // The map shows tiles only with a MapServiceToken; the page asks for one
                let mapToken = try root.findName("MapToken") as! PasswordBox
                let setToken = try root.findName("SetToken") as! Button
                setToken.click.addHandler { _, _ in
                    map.mapServiceToken = mapToken.password
                }
                mapToken.keyDown.addHandler { _, args in
                    if args?.key == .enter {
                        map.mapServiceToken = mapToken.password
                    }
                }
                """,
            stretches: true,
            wire: { root in
                let map = try root.findName("Map1") as! MapControl

                map.center = Geopoint(BasicGeoposition(latitude: 0, longitude: 0, altitude: 0))
                map.zoomLevel = 1

                let icon = MapIcon()
                icon.location = Geopoint(BasicGeoposition(latitude: -30.034647, longitude: -51.217659, altitude: 0))
                let landmarksLayer = MapElementsLayer()
                landmarksLayer.mapElements?.append(icon)
                map.layers?.append(landmarksLayer)

                let mapToken = try root.findName("MapToken") as! PasswordBox
                let setToken = try root.findName("SetToken") as! Button
                setToken.click.addHandler { _, _ in
                    map.mapServiceToken = mapToken.password
                }
                mapToken.keyDown.addHandler { _, args in
                    if args?.key == .enter {
                        map.mapServiceToken = mapToken.password
                    }
                }
            })
    }

    // 行内链接之间的空格有意义，照上游写成一行并保留空白（xml:space="preserve"）。
    private static let introXAML = """
        <StackPanel>
            <TextBlock Margin="0,0,0,12" TextWrapping="Wrap"><Span xml:space="preserve"><Run>Follow instructions </Run><Hyperlink NavigateUri="https://learn.microsoft.com/azure/azure-maps/how-to-manage-account-keys">here</Hyperlink><Run> to obtain your MapServiceToken.</Run></Span></TextBlock>
            <Image Name="Example" Height="320" HorizontalAlignment="Left" AutomationProperties.AccessibilityView="Raw"/>
        </StackPanel>
        """
}
