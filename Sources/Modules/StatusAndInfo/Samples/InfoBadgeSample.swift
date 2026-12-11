import ControlsModule
import RsUI
import WinUI

/// InfoBadge 的示例，对应上游 Samples/InfoBadge/InfoBadgePage.xaml。上游在 NavigationView 里放了一个空的 Frame，这里没有带。
enum InfoBadgeSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            embeddedInNavigationView(),
            differentStyles(),
            insideAnotherControl(),
            dynamicValue(),
        ]
    }

    private static func embeddedInNavigationView() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: displayModeOptionsXAML)
        return ControlExample(
            header: tr("InfoBadge embedded in NavigationView"),
            xaml: """
                <NavigationView Name="nvSample1" Height="300" PaneDisplayMode="Left">
                    <NavigationView.MenuItems>
                        <NavigationViewItem Content="Home" Icon="Home"/>
                        <NavigationViewItem Content="Account" Icon="Contact"/>
                        <NavigationViewItem Name="InboxPage" AutomationProperties.Name="Inbox, 5 notifications"
                                            Content="Inbox" Icon="Mail">
                            <NavigationViewItem.InfoBadge>
                                <InfoBadge Name="infoBadge1" Value="5"/>
                            </NavigationViewItem.InfoBadge>
                        </NavigationViewItem>
                    </NavigationView.MenuItems>
                </NavigationView>
                """,
            swift: """
                let navView = try XamlReader.load(xaml) as! NavigationView
                let infoBadge = try navView.findName("infoBadge1") as! InfoBadge

                // Options: ToggleSwitch "InfoBadge Opacity" (on), ComboBox "Display Mode" (LeftExpanded, LeftCompact, Top)
                let toggleInfoBadgeOpacity: ToggleSwitch = options.requireElement("ToggleInfoBadgeOpacity")
                toggleInfoBadgeOpacity.toggled.addHandler { sender, _ in
                    infoBadge.opacity = (sender as! ToggleSwitch).isOn ? 1 : 0
                }
                let displayMode: ComboBox = options.requireElement("NavigationViewDisplayMode")
                displayMode.selectionChanged.addHandler { sender, _ in
                    switch Int((sender as! ComboBox).selectedIndex) {
                    case 0: navView.paneDisplayMode = .left; navView.isPaneOpen = true
                    case 1: navView.paneDisplayMode = .leftCompact; navView.isPaneOpen = false
                    default: navView.paneDisplayMode = .top; navView.isPaneOpen = true
                    }
                }
                """,
            options: options,
            stretches: true,
            wire: { root in
                let navView = root as! NavigationView
                let infoBadge = try navView.findName("infoBadge1") as! InfoBadge

                let toggleInfoBadgeOpacity: ToggleSwitch = options.requireElement("ToggleInfoBadgeOpacity")
                toggleInfoBadgeOpacity.toggled.addHandler { sender, _ in
                    infoBadge.opacity = (sender as! ToggleSwitch).isOn ? 1 : 0
                }
                let displayMode: ComboBox = options.requireElement("NavigationViewDisplayMode")
                displayMode.selectionChanged.addHandler { sender, _ in
                    switch Int((sender as! ComboBox).selectedIndex) {
                    case 0:
                        navView.paneDisplayMode = .left
                        navView.isPaneOpen = true
                    case 1:
                        navView.paneDisplayMode = .leftCompact
                        navView.isPaneOpen = false
                    default:
                        navView.paneDisplayMode = .top
                        navView.isPaneOpen = true
                    }
                }
            })
    }

    private static func differentStyles() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: styleOptionsXAML)
        return ControlExample(
            header: tr("Different InfoBadge Styles"),
            xaml: """
                <StackPanel HorizontalAlignment="Center" Spacing="20" Orientation="Horizontal">
                    <InfoBadge Name="infoBadge2" HorizontalAlignment="Right" Style="{StaticResource AttentionIconInfoBadgeStyle}"/>
                    <InfoBadge Name="infoBadge3" HorizontalAlignment="Right" Style="{StaticResource AttentionValueInfoBadgeStyle}"
                               Value="10"/>
                    <InfoBadge Name="infoBadge4" VerticalAlignment="Center" Style="{StaticResource AttentionDotInfoBadgeStyle}"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let iconBadge = try root.findName("infoBadge2") as! InfoBadge
                let valueBadge = try root.findName("infoBadge3") as! InfoBadge
                let dotBadge = try root.findName("infoBadge4") as! InfoBadge

                // Options: ComboBox "Styles" (Attention, Informational, Success, Critical)
                let styles: ComboBox = options.requireElement("InfoBadgeStyleComboBox")
                styles.selectionChanged.addHandler { sender, _ in
                    let names = ["Attention", "Informational", "Success", "Critical"]
                    let name = names[Int((sender as! ComboBox).selectedIndex)]
                    iconBadge.style = Application.current.resources.lookup("\\(name)IconInfoBadgeStyle") as? Style
                    valueBadge.style = Application.current.resources.lookup("\\(name)ValueInfoBadgeStyle") as? Style
                    dotBadge.style = Application.current.resources.lookup("\\(name)DotInfoBadgeStyle") as? Style
                }
                """,
            options: options,
            stretches: true,
            wire: { root in
                let root = root as! StackPanel
                let iconBadge = try root.findName("infoBadge2") as! InfoBadge
                let valueBadge = try root.findName("infoBadge3") as! InfoBadge
                let dotBadge = try root.findName("infoBadge4") as! InfoBadge

                let styles: ComboBox = options.requireElement("InfoBadgeStyleComboBox")
                styles.selectionChanged.addHandler { sender, _ in
                    let names = ["Attention", "Informational", "Success", "Critical"]
                    let name = names[Int((sender as! ComboBox).selectedIndex)]
                    iconBadge.style = Application.current.resources.lookup("\(name)IconInfoBadgeStyle") as? Style
                    valueBadge.style = Application.current.resources.lookup("\(name)ValueInfoBadgeStyle") as? Style
                    dotBadge.style = Application.current.resources.lookup("\(name)DotInfoBadgeStyle") as? Style
                }
            })
    }

    private static func insideAnotherControl() -> ControlExample {
        ControlExample(
            header: tr("Placing an InfoBadge Inside Another Control"),
            xaml: """
                <Button Name="Example3Button" Width="200" Height="60" Padding="0" HorizontalAlignment="Center"
                        HorizontalContentAlignment="Stretch" VerticalContentAlignment="Stretch"
                        AutomationProperties.Name="Example3Button" ToolTipService.ToolTip="Refresh required">
                    <Grid>
                        <SymbolIcon HorizontalAlignment="Center" Symbol="Sync"/>
                        <InfoBadge HorizontalAlignment="Right" VerticalAlignment="Top" Background="#C42B1C">
                            <InfoBadge.IconSource>
                                <FontIconSource FontFamily="{StaticResource SymbolThemeFontFamily}" Glyph="&#xF13C;"/>
                            </InfoBadge.IconSource>
                        </InfoBadge>
                    </Grid>
                </Button>
                """,
            stretches: true)
    }

    private static func dynamicValue() -> ControlExample {
        let valueNumberBox = NumberBox()
        valueNumberBox.header = "InfoBadge Value"
        valueNumberBox.minimum = -1
        valueNumberBox.spinButtonPlacementMode = .inline
        valueNumberBox.value = 1

        return ControlExample(
            header: tr("InfoBadge with Dynamic Value"),
            xaml: """
                <InfoBadge Name="DynamicInfoBadge" HorizontalAlignment="Center" Value="1"/>
                """,
            swift: """
                let dynamicInfoBadge = try XamlReader.load(xaml) as! InfoBadge

                // Options: NumberBox "InfoBadge Value"
                let valueNumberBox = NumberBox()
                valueNumberBox.header = "InfoBadge Value"
                valueNumberBox.minimum = -1
                valueNumberBox.spinButtonPlacementMode = .inline
                valueNumberBox.value = 1  // the badge starts on this value too

                valueNumberBox.valueChanged.addHandler { sender, _ in
                    // An emptied box reports NaN and is left out, as upstream's (int) cast; -1 shows the badge as a dot
                    guard let value = sender?.value, value.isFinite, value >= -1 else { return }
                    dynamicInfoBadge.value = int32(value)
                }
                """,
            options: valueNumberBox,
            wire: { root in
                let dynamicInfoBadge = root as! InfoBadge

                valueNumberBox.valueChanged.addHandler { sender, _ in
                    guard let value = sender?.value, value.isFinite, value >= -1 else { return }
                    dynamicInfoBadge.value = int32(value)
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let displayModeOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="160">
            <ToggleSwitch Name="ToggleInfoBadgeOpacity" Header="InfoBadge Opacity" IsOn="True"/>
            <ComboBox Name="NavigationViewDisplayMode" Header="Display Mode" SelectedIndex="0">
                <ComboBoxItem>LeftExpanded</ComboBoxItem>
                <ComboBoxItem>LeftCompact</ComboBoxItem>
                <ComboBoxItem>Top</ComboBoxItem>
            </ComboBox>
        </StackPanel>
        """

    private static let styleOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="160">
            <ComboBox Name="InfoBadgeStyleComboBox" Header="Styles" SelectedIndex="0">
                <ComboBoxItem>Attention</ComboBoxItem>
                <ComboBoxItem>Informational</ComboBoxItem>
                <ComboBoxItem>Success</ComboBoxItem>
                <ComboBoxItem>Critical</ComboBoxItem>
            </ComboBox>
        </StackPanel>
        """
}
