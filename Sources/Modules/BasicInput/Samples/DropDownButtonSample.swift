import ControlsModule
import RsUI

/// DropDownButton 的示例，对应上游 Samples/DropDownButton/DropDownButtonPage.xaml。
enum DropDownButtonSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("Simple DropDownButton"),
                xaml: """
                    <DropDownButton Content="Email">
                        <DropDownButton.Flyout>
                            <MenuFlyout Placement="BottomEdgeAlignedLeft">
                                <MenuFlyoutItem Text="Send"/>
                                <MenuFlyoutItem Text="Reply"/>
                                <MenuFlyoutItem Text="Reply All"/>
                            </MenuFlyout>
                        </DropDownButton.Flyout>
                    </DropDownButton>
                    """),
            ControlExample(
                header: tr("DropDownButton with Icons"),
                xaml: """
                    <DropDownButton AutomationProperties.Name="Email">
                        <DropDownButton.Content>
                            <FontIcon Glyph="&#xE715;"/>
                        </DropDownButton.Content>
                        <DropDownButton.Flyout>
                            <MenuFlyout Placement="BottomEdgeAlignedLeft">
                                <MenuFlyoutItem Text="Send">
                                    <MenuFlyoutItem.Icon>
                                        <FontIcon Glyph="&#xE725;"/>
                                    </MenuFlyoutItem.Icon>
                                </MenuFlyoutItem>
                                <MenuFlyoutItem Text="Reply">
                                    <MenuFlyoutItem.Icon>
                                        <FontIcon Glyph="&#xE8CA;"/>
                                    </MenuFlyoutItem.Icon>
                                </MenuFlyoutItem>
                                <MenuFlyoutItem Text="Reply All">
                                    <MenuFlyoutItem.Icon>
                                        <FontIcon Glyph="&#xE8C2;"/>
                                    </MenuFlyoutItem.Icon>
                                </MenuFlyoutItem>
                            </MenuFlyout>
                        </DropDownButton.Flyout>
                    </DropDownButton>
                    """),
        ]
    }
}
