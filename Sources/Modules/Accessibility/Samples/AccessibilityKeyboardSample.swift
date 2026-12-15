import ControlsModule
import RsUI
import UWP
import WinAppSDK
import WinUI

/// AccessibilityKeyboard 的示例，对应上游 Samples/AccessibilityKeyboard/AccessibilityKeyboardPage.xaml。
/// 上游的页面是说明文字夹着示例，说明文字作为 prose 跟在各自示例的前面；标题带 HeadingLevel，同上游。
/// 上游这一页的示例都没有标题，这里同样不带。
enum AccessibilityKeyboardSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: "",
                prose: """
                    <StackPanel Spacing="12">
                        <RichTextBlock>
                            <Paragraph>
                                Accessibility is about building experiences that make your Windows application usable by people of all abilities.
                                For more information about designing accessible apps:
                                <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/accessibility/accessibility-overview">Accessibility overview</Hyperlink>.<LineBreak/>
                                <LineBreak/>
                                If your app does not provide good keyboard access, users who are blind or have mobility issues can have difficulty
                                using your app or may not be able to use it at all.<LineBreak/>
                            </Paragraph>
                        </RichTextBlock>

                        <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level2" Style="{ThemeResource SubtitleTextBlockStyle}"
                                   Text="Tab order"/>

                        <RichTextBlock>
                            <Paragraph>
                                To use the keyboard with a control, the control must have focus. The most common way to receive focus is via <Bold>Tab navigation</Bold>,
                                which cycles through controls that are <Bold>tab stops</Bold>.
                                The order of these tab stops is called the <Bold>tab order</Bold>.<LineBreak/>
                            </Paragraph>
                            <Paragraph>
                                All interactive controls, like buttons, should be tab stops (unless they are in a group that's accessible in some other way),
                                but non-interactive controls, like labels, should not.
                                Try to put initial focus on the most useful or logical element.<LineBreak/>
                            </Paragraph>
                            <Paragraph>
                                See <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/input/keyboard-interactions">Keyboard interactions</Hyperlink>
                                and <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/accessibility/keyboard-accessibility">Keyboard accessibility</Hyperlink>.
                            </Paragraph>
                        </RichTextBlock>

                        <TextBlock AutomationProperties.HeadingLevel="Level3" Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Automatic tab order"/>

                        <RichTextBlock>
                            <Paragraph>
                                By default, tab order matches the order elements are defined in XAML. This is usually the best order:
                            </Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """,
                xaml: """
                    <StackPanel Spacing="4">
                        <Button Content="First"/>
                        <!--  Non-interactive controls should not be in the tab order  -->
                        <TextBlock Text="(not present)" TextWrapping="WrapWholeWords"/>
                        <Button Content="Second"/>
                        <!--  Disabled controls should not be in the tab order  -->
                        <Button Content="(not present)" IsEnabled="False"/>
                        <Button Content="Third"/>
                    </StackPanel>
                    """),
            ControlExample(
                header: "",
                prose: """
                    <StackPanel Spacing="12">
                        <TextBlock AutomationProperties.HeadingLevel="Level3" Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Manual tab order"/>

                        <RichTextBlock>
                            <Paragraph>
                                When the XAML order doesn't match the "logical" tab order, though, you can specify tab order manually:
                            </Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """,
                xaml: """
                    <Grid ColumnSpacing="8" RowSpacing="8">
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                        </Grid.RowDefinitions>
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="Auto"/>
                            <ColumnDefinition Width="Auto"/>
                            <ColumnDefinition Width="Auto"/>
                        </Grid.ColumnDefinitions>

                        <TextBlock Grid.Column="1" HorizontalAlignment="Center" Text="Column 1" TextWrapping="WrapWholeWords"/>
                        <TextBlock Grid.Column="2" HorizontalAlignment="Center" Text="Column 2" TextWrapping="WrapWholeWords"/>

                        <!--
                            This example is a bit contrived, since you could fix the
                            tab order by reordering the elements in the XAML, but
                            sometimes that is not easy to do.
                        -->
                        <TextBlock Grid.Row="1" VerticalAlignment="Center" Text="Row 1" TextWrapping="WrapWholeWords"/>
                        <Button Grid.Row="1" Grid.Column="1" HorizontalAlignment="Stretch" Content="First stop" TabIndex="1"/>
                        <Button Grid.Row="1" Grid.Column="2" Content="Third stop" TabIndex="3"/>

                        <TextBlock Grid.Row="2" VerticalAlignment="Center" Text="Row 2" TextWrapping="WrapWholeWords"/>
                        <Button Grid.Row="2" Grid.Column="1" HorizontalAlignment="Stretch" Content="Second stop" TabIndex="2"/>
                        <Button Grid.Row="2" Grid.Column="2" HorizontalAlignment="Stretch" Content="Not a stop" IsTabStop="False"/>
                    </Grid>
                    """),
            ControlExample(
                header: "",
                prose: """
                    <StackPanel Spacing="12">
                        <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level2" Style="{ThemeResource SubtitleTextBlockStyle}"
                                   Text="Arrow keys"/>

                        <RichTextBlock>
                            <Paragraph>
                                Users expect groups of similar, related controls to be navigable via <Bold>Arrow keys</Bold>, too.
                                This can be instead of <Italic>or</Italic> in addition to tab navigation, depending on the situation.<LineBreak/>
                            </Paragraph>
                            <Paragraph>
                                Groups of controls that support arrow key navigation typically support Home/End and PgUp/PgDn, too.
                            </Paragraph>
                        </RichTextBlock>

                        <TextBlock Margin="0,8,0,0" Text="See also:" TextWrapping="WrapWholeWords"/>
                        <ItemsControl AutomationProperties.Name="Arrow keys references">
                            <HyperlinkButton Content="Keyboard interactions: Navigation"
                                             NavigateUri="https://learn.microsoft.com/windows/apps/design/input/keyboard-interactions#navigation"/>
                            <HyperlinkButton Content="Keyboard interactions: Home and End keys"
                                             NavigateUri="https://learn.microsoft.com/windows/apps/design/input/keyboard-interactions#home-and-end-keys"/>
                            <HyperlinkButton Content="Keyboard interactions: Page up and Page down keys"
                                             NavigateUri="https://learn.microsoft.com/windows/apps/design/input/keyboard-interactions#page-up-and-page-down-keys"/>
                            <HyperlinkButton Content="Keyboard interactions: Control group"
                                             NavigateUri="https://learn.microsoft.com/windows/apps/design/input/keyboard-interactions#control-group"/>
                        </ItemsControl>

                        <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level3" Style="{ThemeResource BodyStrongTextBlockStyle}"
                                   Text="Automatically supporting arrow keys"/>

                        <RichTextBlock>
                            <Paragraph>
                                Most controls that group elements support arrow keys (and Home/End and PgUp/PgDn) by default:
                            </Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """,
                xaml: """
                    <StackPanel Orientation="Vertical">
                        <!--  ListViews fully support arrow keys, for example  -->
                        <ListView Width="300" AutomationProperties.Name="Colors">
                            <ListViewItem>Red</ListViewItem>
                            <ListViewItem>Blue</ListViewItem>
                            <ListViewItem>Green</ListViewItem>
                            <ListViewItem>Yellow</ListViewItem>
                        </ListView>
                        <TextBlock Style="{ThemeResource CaptionTextBlockStyle}" Text="Tab navigates to the control, arrow keys navigate within the control"/>
                    </StackPanel>
                    """),
            ControlExample(
                header: "",
                prose: """
                    <StackPanel Spacing="12">
                        <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level3" Style="{ThemeResource BodyStrongTextBlockStyle}"
                                   Text="Manually supporting arrow keys with XYFocusKeyboardNavigation"/>

                        <RichTextBlock>
                            <Paragraph>
                                You can enable arrow key navigation between items manually, too.<LineBreak/>
                            </Paragraph>
                            <Paragraph>
                                Note that if you're implementing a list of items, users may expect additional affordances like
                                support for Home/End, PgUp/PgDn, and additional accessibility properties like
                                PositionInSet and SizeOfSet. Keyboard navigation can get complicated, but getting
                                it right can make your app a lot easier to use — for everyone.<LineBreak/>
                            </Paragraph>
                            <Paragraph>
                                See <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/input/focus-navigation">Focus navigation for keyboard, gamepad, remote control, and accessibility tools</Hyperlink>
                                and <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/accessibility/keyboard-accessibility">Keyboard accessibility</Hyperlink>.
                            </Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """,
                xaml: """
                    <StackPanel Spacing="4">
                        <StackPanel Padding="8" AutomationProperties.Name="Potatoes?" Spacing="8"
                                    Background="{ThemeResource CardBackgroundFillColorSecondaryBrush}" BorderBrush="{ThemeResource SurfaceStrokeColorDefaultBrush}"
                                    BorderThickness="1" CornerRadius="4">
                            <TextBlock Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Potatoes?"/>
                            <!--
                                XYFocusKeyboardNavigation enables arrow keys between the buttons.

                                Note that:

                                - The buttons are still tabbable by default
                                - Home/End and PgUp/PgDn do not work
                                - Screen readers do not read PositionInSet/SizeOfSet ("1 of 3")

                                All of that would require custom work.
                            -->
                            <StackPanel Orientation="Horizontal" Spacing="4" XYFocusKeyboardNavigation="Enabled">
                                <Button Content="Boil 'em"/>
                                <Button Content="Mash 'em"/>
                                <Button Content="Stick 'em in a stew"/>
                            </StackPanel>
                        </StackPanel>
                        <TextBlock Style="{ThemeResource CaptionTextBlockStyle}" Text="Arrow keys navigate between each button, but tab still navigates between each button, and other buttons like Home/End do not work"/>
                    </StackPanel>
                    """),
            accelerators(),
            accessKeys(),
        ]
    }

    private static func accelerators() -> ControlExample {
        ControlExample(
            header: "",
            prose: """
                <StackPanel Spacing="12">
                    <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level2" Style="{ThemeResource SubtitleTextBlockStyle}"
                               Text="Keyboard shortcuts"/>

                    <RichTextBlock>
                        <Paragraph>
                            Keyboard shortcuts are extremely helpful for Narrator users, keyboard users, and power users.
                            Since keyboard shortcuts generally lack the ability to quickly switch between sections of UI like a mouse can,
                            adding a few keyboard shortcuts for common actions can make your app much easier to use.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            WinUI 3 offers 2 types of keyboard shortcuts: <Bold>Accelerators</Bold> and <Bold>Access keys</Bold>.
                            Accelerators invoke specific app commands, while access keys set focus to specific parts of your UI.
                        </Paragraph>
                    </RichTextBlock>

                    <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level3" Style="{ThemeResource BodyStrongTextBlockStyle}"
                               Text="Accelerators"/>

                    <RichTextBlock>
                        <Paragraph>
                            Accelerators are hotkeys (typically starting with the Ctrl key) that invoke specific app commands.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            It's important to provide an easy way of discovering keyboard accelerators. For example, with tooltips, visible labels,
                            AutomationProperties.AcceleratorKey, accessible descriptions, etc.
                            By default, WinUI adds a tooltip with the hotkey, but consider including the accelerator manually if you use a custom tooltip.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            See <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/input/keyboard-accelerators">Keyboard accelerators</Hyperlink>.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            xaml: """
                <Grid ColumnSpacing="8" RowSpacing="8">
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>

                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                    </Grid.ColumnDefinitions>

                    <Rectangle Name="ColorRectangle" Grid.ColumnSpan="3" Height="30" Fill="Red" RadiusX="4" RadiusY="4"/>

                    <Button Name="MakeRedButton" Grid.Row="1" AutomationProperties.AcceleratorKey="Ctrl+R" Content="Red">
                        <Button.KeyboardAccelerators>
                            <KeyboardAccelerator Key="R" Modifiers="Control"/>
                        </Button.KeyboardAccelerators>
                    </Button>

                    <Button Name="MakeBlueButton" Grid.Row="1" Grid.Column="1" AutomationProperties.AcceleratorKey="Ctrl+B" Content="Blue">
                        <Button.KeyboardAccelerators>
                            <KeyboardAccelerator Key="B" Modifiers="Control"/>
                        </Button.KeyboardAccelerators>
                    </Button>

                    <!--
                        Chartreuse is an uncommon color, so we explain it in the tooltip.
                        This replaces the auto-generated tooltip, so we manually mention
                        the hotkey in the custom tooltip.
                    -->
                    <Button Name="MakeChartreuseButton" Grid.Row="1" Grid.Column="2" AutomationProperties.AcceleratorKey="Ctrl+G" Content="Chartreuse"
                            ToolTipService.ToolTip="A greenish-yellow (Ctrl+G)">
                        <Button.KeyboardAccelerators>
                            <KeyboardAccelerator Key="G" Modifiers="Control"/>
                        </Button.KeyboardAccelerators>
                    </Button>

                    <TextBlock Grid.Row="2" Grid.ColumnSpan="4" Style="{StaticResource CaptionTextBlockStyle}"
                               Text="Ctrl+R, Ctrl+B, and Ctrl+G trigger Red, Blue, and Chartreuse respectively"/>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let colorRectangle = try root.findName("ColorRectangle") as! Rectangle

                for (name, color) in [("Red", Colors.red), ("Blue", Colors.blue), ("Chartreuse", Colors.chartreuse)] {
                    let button = try root.findName("Make\\(name)Button") as! Button
                    button.click.addHandler { _, _ in colorRectangle.fill = SolidColorBrush(color) }
                }
                """,
            wire: { root in
                let colorRectangle = try root.findName("ColorRectangle") as! Rectangle

                for (name, color) in [("Red", Colors.red), ("Blue", Colors.blue), ("Chartreuse", Colors.chartreuse)] {
                    let button = try root.findName("Make\(name)Button") as! Button
                    button.click.addHandler { _, _ in colorRectangle.fill = SolidColorBrush(color) }
                }
            })
    }

    private static func accessKeys() -> ControlExample {
        ControlExample(
            header: "",
            prose: """
                <StackPanel Spacing="12">
                    <TextBlock AutomationProperties.HeadingLevel="Level3" Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Access keys"/>

                    <RichTextBlock>
                        <Paragraph>
                            Access keys are keyboard shortcuts, starting with Alt, that move system focus around your UI.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            When users press the Alt key, WinUI shows <Bold>Key Tips</Bold>
                            next to each control with an access key,
                            so users can discover them. WinUI also populates AccessKey UIA property, so screen reader users can learn
                            access keys, too.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            See <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/input/access-keys">Access keys</Hyperlink>.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            xaml: """
                <StackPanel Orientation="Vertical">
                    <MenuBar>
                        <MenuBarItem Title="File" AccessKey="F">
                            <MenuFlyoutItem AccessKey="N" Text="New"/>
                            <MenuFlyoutItem AccessKey="O" Text="Open..."/>
                            <MenuFlyoutItem AccessKey="S" Text="Save"/>
                            <MenuFlyoutItem AccessKey="E" Text="Exit"/>
                        </MenuBarItem>

                        <MenuBarItem Title="Edit" AccessKey="E">
                            <MenuFlyoutItem AccessKey="U" Text="Undo"/>
                            <MenuFlyoutItem AccessKey="X" Text="Cut"/>
                            <MenuFlyoutItem AccessKey="C" Text="Copy"/>
                            <MenuFlyoutItem AccessKey="V" Text="Paste"/>
                        </MenuBarItem>

                        <MenuBarItem Title="Help" AccessKey="H">
                            <MenuFlyoutItem AccessKey="A" Text="About"/>
                        </MenuBarItem>
                    </MenuBar>
                    <TextBlock Style="{StaticResource CaptionTextBlockStyle}"
                               Text="Press and release Alt to display Key Tips; use Alt+letter to move focus to items"/>
                </StackPanel>
                """)
    }
}
