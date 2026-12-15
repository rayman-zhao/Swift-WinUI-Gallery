import ControlsModule
import RsUI
import WinUI

/// AccessibilityScreenReader 的示例，对应上游 Samples/AccessibilityScreenReader/AccessibilityScreenReaderPage.xaml。
/// 上游的页面是说明文字夹着示例，说明文字作为 prose 跟在各自示例的前面；标题带 HeadingLevel，同上游。
/// 上游示例里靠 x:Bind 设置的 LabeledBy、FullDescription 和图片路径在代码里接；输出文字的字号（上游的页面资源
/// ScreenReaderOutputStyle）直接写在元素上。
/// 上游用 x:String 条目加 DataTemplate 的列表这里写成 ListViewItem（XamlReader 没有 x:Bind），容器同样自动报告集合中的位置。
enum AccessibilityScreenReaderSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            nameFromContent(),
            nameFromHeader(),
            nameOnListView(),
            nameOnImage(),
            labeledBy(),
            descriptionAndHelpText(),
            positionInSet(),
            removeFromContentTree(),
            landmarks(),
            headings(),
            controlGroups(),
        ]
    }

    private static func nameFromContent() -> ControlExample {
        ControlExample(
            header: "",
            prose: """
                <StackPanel Spacing="12">
                    <RichTextBlock>
                        <Paragraph>
                            Accessibility is about building experiences that make your Windows application usable by people of all abilities.
                            For more information about designing accessible apps:
                            <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/accessibility/accessibility-overview">Accessibility overview</Hyperlink>.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            Screen readers, such as <Hyperlink NavigateUri="https://support.microsoft.com/windows/complete-guide-to-narrator-e4397a0d-ef4f-b386-d8ae-c172f109bdb1">Narrator</Hyperlink>,
                            convert text into spoken words to help blind or low vision users.
                            Screen readers use the UI Automation (UIA) names of each control to report their name, role and content.
                        </Paragraph>
                    </RichTextBlock>

                    <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level2" Style="{ThemeResource SubtitleTextBlockStyle}" Text="Accessible names"/>

                    <RichTextBlock>
                        <Paragraph>
                            An <Bold>accessible name</Bold>
                            is a short, descriptive text string that a screen reader uses to describe a UI element.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            Typically, the accessible name should be short and match the visual label of the control.
                            Screen reader users will hear this name every time they navigate to that control.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            If the control's content can be converted to a string, an accessible name is automatically determined from the visible
                            text. However, elements such as images or input fields need to have a custom accessible name.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            See <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/accessibility/basic-accessibility-information#accessible-name">Expose basic accessibility information#Accessible name</Hyperlink>
                            and <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/accessibility/basic-accessibility-information#name-from-inner-text">Expose basic accessibility information#Name from inner text</Hyperlink>.
                        </Paragraph>
                    </RichTextBlock>

                    <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level3" Style="{ThemeResource BodyStrongTextBlockStyle}"
                               Text="Getting an accessible name automatically"/>

                    <RichTextBlock>
                        <Paragraph>
                            For most controls, XAML automatically sets an accessible name from the control's content (if the content is a string).
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            xaml: """
                <StackPanel Spacing="12">
                    <!--  Most controls automatically get names from their content  -->
                    <Button Content="Download survey"/>
                    <RichTextBlock FontSize="12">
                        <Paragraph>
                            Screen readers will read this button as <Bold>Download survey</Bold>.
                            The name is automatically derived from the Button's Content.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """)
    }

    private static func nameFromHeader() -> ControlExample {
        ControlExample(
            header: "",
            xaml: """
                <StackPanel Spacing="12">
                    <!--  Headers are promoted to name  -->
                    <TextBox Width="200" HorizontalAlignment="Left" Header="Name"/>

                    <!--  As are placeholders  -->
                    <TextBox Width="200" HorizontalAlignment="Left" PlaceholderText="Nickname"/>

                    <!--  If both are provided, headers are name and placeholders are moved to description  -->
                    <TextBox MinWidth="200" HorizontalAlignment="Left" Header="Email" PlaceholderText="test@example.com"/>

                    <RichTextBlock FontSize="12">
                        <Paragraph>
                            Screen readers will read these TextBoxes as <Bold>Name</Bold>,
                            <Bold>Nickname</Bold> and <Bold>Email</Bold>.
                            The names are automatically derived from their headers or placeholders.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            When both Header and PlaceholderText are present, Header is used as name and PlaceholderText is used as description.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """)
    }

    private static func nameOnListView() -> ControlExample {
        ControlExample(
            header: "",
            prose: """
                <StackPanel Spacing="12">
                    <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level3" Style="{ThemeResource BodyStrongTextBlockStyle}"
                               Text="Setting an accessible name manually"/>

                    <RichTextBlock>
                        <Paragraph>
                            Controls without stringable content will not get an accessible name automatically.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            xaml: """
                <StackPanel Spacing="12">
                    <!--  Add a name to this ListView to be heard when screen reader users enter it  -->
                    <ListView Width="300" HorizontalAlignment="Left" AutomationProperties.Name="Contacts">
                        <ListViewItem>Nathan Quinn</ListViewItem>
                        <ListViewItem>Jessica Lamber</ListViewItem>
                        <ListViewItem>Carl Bond</ListViewItem>
                        <ListViewItem>Jessica Russel</ListViewItem>
                    </ListView>
                    <RichTextBlock FontSize="12">
                        <Paragraph>
                            Screen readers will read this ListView as <Bold>Contacts</Bold>,
                            while each item will be read using its respective text content.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """)
    }

    private static func nameOnImage() -> ControlExample {
        ControlExample(
            header: "",
            xaml: """
                <StackPanel Spacing="12">
                    <!--  Add "alt text" to this image so screen reader users can understand it  -->
                    <Border CornerRadius="{StaticResource ControlCornerRadius}">
                        <Image Name="Grapes" Height="150" HorizontalAlignment="Left" AutomationProperties.Name="Grapes"/>
                    </Border>

                    <RichTextBlock FontSize="12">
                        <Paragraph>
                            The image above will be read out as <Bold>Grapes</Bold>.
                            To navigate in Narrator through elements that aren't focusable, use Caps + Left/Right arrow.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel

                // The bundled image is loaded in code; the accessible name is set in XAML
                let grapes = try root.findName("Grapes") as! Image
                grapes.source = sampleImage("grapes")
                """,
            wire: { root in
                (try root.findName("Grapes") as! Image).source = sampleImage("grapes")
            })
    }

    private static func labeledBy() -> ControlExample {
        ControlExample(
            header: "",
            prose: """
                <StackPanel Spacing="12">
                    <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level3" Style="{ThemeResource BodyStrongTextBlockStyle}"
                               Text="Using another control to provide an accessible name"/>

                    <RichTextBlock>
                        <Paragraph>
                            Controls with accessible names can be used as labels for other controls. They should be removed from the UIA tree (see <Bold>Visual tree</Bold>
                            below), to avoid being redundant.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            xaml: """
                <StackPanel Spacing="8">
                    <TextBlock Name="InputLabel" AutomationProperties.AccessibilityView="Raw" Style="{ThemeResource BodyTextBlockStyle}" Text="Searching Photos:"/>
                    <TextBox Name="Input" Width="200" HorizontalAlignment="Left"/>
                    <RichTextBlock FontSize="12">
                        <Paragraph>
                            The TextBox above is labeled by the TextBlock and will be read as <Bold>Searching Photos</Bold>.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let input = try root.findName("Input") as! TextBox
                let inputLabel = try root.findName("InputLabel") as! TextBlock

                // The label names the TextBox (upstream sets it with x:Bind)
                try AutomationProperties.setLabeledBy(input, inputLabel)
                """,
            wire: { root in
                try AutomationProperties.setLabeledBy(
                    try root.findName("Input") as! TextBox, try root.findName("InputLabel") as! TextBlock)
            })
    }

    private static func descriptionAndHelpText() -> ControlExample {
        ControlExample(
            header: tr("Description and help text: add descriptions and help text to controls"),
            prose: """
                <StackPanel Spacing="12">
                    <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level2" Style="{ThemeResource SubtitleTextBlockStyle}"
                               Text="Common accessibility properties"/>

                    <RichTextBlock>
                        <Paragraph>
                            Besides accessible name, common accessibility properties include:<LineBreak/>
                            <LineBreak/>
                            - Description and help text<LineBreak/>
                            - Position in set<LineBreak/>
                            - Headings and landmarks (see below)<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            See <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/accessibility/basic-accessibility-information">Expose basic accessibility information</Hyperlink>
                            and <Hyperlink NavigateUri="https://learn.microsoft.com/accessibility-tools-docs/items/uwpxaml/control_fulldescription_describedby_helptext">UWP XAML: Setting supplemental information on a control</Hyperlink>.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            xaml: """
                <StackPanel Spacing="8">
                    <!--  Use FullDescription to connect visible descriptions to their controls  -->
                    <StackPanel Spacing="8">
                        <CheckBox Name="ClearCache" Content="Clear cache on exit"/>
                        <TextBlock Name="ClearCacheDescription" AutomationProperties.AccessibilityView="Raw" Foreground="{ThemeResource TextFillColorSecondaryBrush}"
                                   Text="Deletes all cached items when closing the browser. This includes cookies, images, and browsing history."/>
                    </StackPanel>

                    <!--  Use HelpText and/or tooltips to explain nuances of controls  -->
                    <Button AutomationProperties.HelpText="Launch the cancellation wizard" Content="Cancel RSS subscriptions"
                            ToolTipService.ToolTip="Launch the cancellation wizard"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let clearCache = try root.findName("ClearCache") as! CheckBox
                let clearCacheDescription = try root.findName("ClearCacheDescription") as! TextBlock

                // The visible description becomes the CheckBox's FullDescription (upstream: x:Bind to the TextBlock's Text)
                try AutomationProperties.setFullDescription(clearCache, clearCacheDescription.text)
                """,
            wire: { root in
                try AutomationProperties.setFullDescription(
                    try root.findName("ClearCache") as! CheckBox, try (root.findName("ClearCacheDescription") as! TextBlock).text)
            })
    }

    private static func positionInSet() -> ControlExample {
        ControlExample(
            header: tr("Position in set: indicate the position of an element within a set"),
            xaml: """
                <StackPanel>
                    <!--  Many controls automatically indicate position in set  -->
                    <TextBlock Name="StudentsLabel" AutomationProperties.AccessibilityView="Raw" Style="{ThemeResource BodyStrongTextBlockStyle}"
                               Text="Students"/>
                    <ListView Name="Students">
                        <ListViewItem>Nathan Quinn</ListViewItem>
                        <ListViewItem>Jessica Lamber</ListViewItem>
                        <ListViewItem>Carl Bond</ListViewItem>
                        <ListViewItem>Jessica Russel</ListViewItem>
                    </ListView>

                    <!--  Custom layouts may need to specify PositionInSet and SizeOfSet manually.  -->
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <Button AutomationProperties.PositionInSet="1" AutomationProperties.SizeOfSet="3" Content="View"/>
                        <Button AutomationProperties.PositionInSet="2" AutomationProperties.SizeOfSet="3" Content="Rename"/>
                        <Button AutomationProperties.PositionInSet="3" AutomationProperties.SizeOfSet="3" Content="Delete"/>
                    </StackPanel>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let students = try root.findName("Students") as! ListView
                let studentsLabel = try root.findName("StudentsLabel") as! TextBlock

                try AutomationProperties.setLabeledBy(students, studentsLabel)
                """,
            wire: { root in
                try AutomationProperties.setLabeledBy(
                    try root.findName("Students") as! ListView, try root.findName("StudentsLabel") as! TextBlock)
            })
    }

    private static func removeFromContentTree() -> ControlExample {
        ControlExample(
            header: tr("Remove a control from the content visual tree"),
            prose: """
                <StackPanel Spacing="12">
                    <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level2" Style="{ThemeResource SubtitleTextBlockStyle}" Text="Visual tree"/>

                    <RichTextBlock>
                        <Paragraph>
                            UIA exposes multiple views of the UI tree: Control, Content, and Raw.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            Most accessibility tools use the "Control" or "Content" views, so you can effectively "hide" redundant or unhelpful controls
                            from screen readers by putting them in the "Raw" view.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            See <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/accessibility/basic-accessibility-information#influencing-the-ui-automation-tree-views">Expose basic accessibility information#Influencing the UI Automation tree views</Hyperlink>.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            xaml: """
                <StackPanel Orientation="Horizontal">
                    <!--
                        The image is not necessary for screen readers as it does not contain any information.
                        Thus we remove it from the content visual tree with AccessibilityView="Raw"
                    -->
                    <Border CornerRadius="{StaticResource ControlCornerRadius}">
                        <Image Name="Treetops" Height="40" VerticalAlignment="Top" AutomationProperties.AccessibilityView="Raw"/>
                    </Border>

                    <TextBlock MaxWidth="400" Margin="8,-4,0,0" TextWrapping="WrapWholeWords">
                        This is some demo text.
                        The image on the right is just for decoration and serves no informational purpose.
                        To prevent Narrator or other screen readers from reading out the image, we set the accessibility view to "Raw" which removes it from the content visual tree.
                    </TextBlock>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel

                // The bundled image is loaded in code; AccessibilityView="Raw" in the XAML keeps it out of the content view
                let treetops = try root.findName("Treetops") as! Image
                treetops.source = sampleImage("treetops")
                """,
            wire: { root in
                (try root.findName("Treetops") as! Image).source = sampleImage("treetops")
            })
    }

    private static func landmarks() -> ControlExample {
        // TODO: 标记和上游一致。实测（WinAppSDK 2.7 + XamlReader）只带 LandmarkType 的面板不进 UIA 树：Navigation / Main / Custom
        // 三个地标都读不到，只有 AutoSuggestBox 自己的 Search 地标有效，在代码里重设 LandmarkType 也一样。要它们出现，得给面板加
        // AccessibilityView 再在代码里重设，或只在代码里设 LocalizedLandmarkType；上游没有这样做，这里先不补。
        ControlExample(
            header: "",
            prose: """
                <StackPanel Spacing="12">
                    <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level2" Style="{ThemeResource SubtitleTextBlockStyle}"
                               Text="Landmarks and headings"/>

                    <RichTextBlock>
                        <Paragraph>
                            <Bold>Landmarks and headings</Bold>
                            indicate, or label, different
                            sections of a user interface for screen readers and other
                            Assistive Technologies (ATs), just like visible headings do for visual users.
                            Marking up your content with landmarks and headings lets
                            screen reader users skim content similarly to sighted users.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            See <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/accessibility/landmarks-and-headings">Landmarks and headings</Hyperlink>.
                        </Paragraph>
                    </RichTextBlock>

                    <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level3" Style="{ThemeResource SubtitleTextBlockStyle}" Text="Landmarks"/>

                    <RichTextBlock>
                        <Paragraph>
                            <Bold>Landmarks</Bold>
                            typically identify big sections of your UI, like "search", "main content", or "navigation." You can also add landmarks with custom names.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            xaml: """
                <StackPanel>
                    <TextBlock Margin="0,0,0,10" HorizontalAlignment="Left" Style="{StaticResource CaptionTextBlockStyle}"
                               Text="The sample below showcases landmarks. To navigate landmarks in Narrator, press D or Shift+D while in Scan mode." TextWrapping="Wrap"/>
                    <Grid>
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="200"/>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="200"/>
                        </Grid.ColumnDefinitions>

                        <!--  The navigation pane for our app  -->
                        <StackPanel Grid.Column="0" Padding="6" AutomationProperties.LandmarkType="Navigation" Spacing="8"
                                    Background="{ThemeResource CardStrokeColorDefaultBrush}" CornerRadius="{StaticResource ControlCornerRadius}">
                            <AutoSuggestBox AutomationProperties.LandmarkType="Search" PlaceholderText="Search"/>
                            <Button Content="Open settings"/>
                        </StackPanel>

                        <!--  The main content of our app  -->
                        <StackPanel Grid.Column="1" Padding="6" AutomationProperties.LandmarkType="Main">
                            <TextBlock TextWrapping="WrapWholeWords">
                                Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
                                Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.
                                Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.
                                Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum
                            </TextBlock>
                        </StackPanel>

                        <!--  A custom sidebar with a custom landmark name  -->
                        <StackPanel Grid.Column="2" Padding="6" AutomationProperties.LandmarkType="Custom" Spacing="8"
                                    AutomationProperties.LocalizedLandmarkType="Current viewers"
                                    Background="{ThemeResource CardStrokeColorDefaultBrush}" CornerRadius="{StaticResource ControlCornerRadius}">
                            <TextBlock AutomationProperties.HeadingLevel="Level1" Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Current viewers"/>
                            <TextBlock FontStyle="Italic" Style="{ThemeResource BodyTextBlockStyle}" Text="(No other users viewing)"/>
                        </StackPanel>
                    </Grid>
                </StackPanel>
                """)
    }

    private static func headings() -> ControlExample {
        ControlExample(
            header: "",
            prose: """
                <StackPanel Spacing="12">
                    <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level3" Style="{ThemeResource SubtitleTextBlockStyle}" Text="Headings"/>

                    <RichTextBlock>
                        <Paragraph>
                            <Bold>Headings</Bold>
                            typically identify smaller groups of content.
                            They usually correspond to the "visual" headings in your UI — the text
                            that labels sections in your UI visually.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            For example, all of the section headings on this page are accessible headings.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            xaml: """
                <StackPanel HorizontalAlignment="Left">
                    <TextBlock Margin="0,0,0,10" HorizontalAlignment="Left" Style="{StaticResource CaptionTextBlockStyle}"
                               Text="The sample below showcases headings. To navigate headings in Narrator, press H or Shift+H while in Scan mode." TextWrapping="Wrap"/>
                    <StackPanel MaxWidth="500" HorizontalAlignment="Left">
                        <!--  Here is the main header for the whole text. It gets HeadingLevel 1  -->
                        <TextBlock AutomationProperties.HeadingLevel="Level1" FontSize="26">Lorem ipsums</TextBlock>
                        <!--  The following TextBlock is the header for the standard lorem ipsum text, thus it is only HeadingLevel 2  -->
                        <TextBlock AutomationProperties.HeadingLevel="Level2" FontSize="22">Lorem ipsum</TextBlock>
                        <TextBlock TextWrapping="WrapWholeWords">
                            Lorem ipsum dolor sit amet, consectetur adipiscing elit.
                            Pellentesque feugiat velit pulvinar, vehicula nisi at, molestie risus.
                            Duis consequat auctor libero vitae consectetur. Nullam efficitur euismod lacinia.
                        </TextBlock>

                        <TextBlock AutomationProperties.HeadingLevel="Level2" FontSize="22">Cat ipsum</TextBlock>
                        <!--  This is the header for the standard cat ipsum section, which is hierarchically below the cat ipsum header, resulting in HeadingLevel 3  -->
                        <TextBlock AutomationProperties.HeadingLevel="Level3" FontSize="18">Standard</TextBlock>
                        <TextBlock TextWrapping="WrapWholeWords">
                            Mice litter kitter kitty litty little kitten big roar roar feed me
                            but i will ruin the couch with my claws and hunt by meowing loudly at 5am next to human.
                        </TextBlock>
                        <TextBlock AutomationProperties.HeadingLevel="Level3" FontSize="18">Cat breeds</TextBlock>
                        <TextBlock TextWrapping="WrapWholeWords">
                            Tabby abyssinian for jaguar. Thai russian blue and ragdoll, ocicat.
                            Mouser puma so american bobtail for donskoy balinese . Scottish fold manx so siamese.
                        </TextBlock>

                        <TextBlock AutomationProperties.HeadingLevel="Level2" FontSize="22">Bacon ipsum</TextBlock>
                        <TextBlock TextWrapping="WrapWholeWords">
                            Bacon ipsum dolor amet meatball nulla labore,
                            tempor sirloin chicken frankfurter tail drumstick ex cupim ground round.
                        </TextBlock>
                    </StackPanel>
                </StackPanel>
                """)
    }

    private static func controlGroups() -> ControlExample {
        ControlExample(
            header: "",
            prose: """
                <StackPanel Spacing="12">
                    <TextBlock Margin="0,20,0,0" AutomationProperties.HeadingLevel="Level3" Style="{ThemeResource SubtitleTextBlockStyle}"
                               Text="Associating smaller groups of controls"/>

                    <RichTextBlock>
                        <Paragraph>
                            You can also group controls together manually, even if the
                            controls don't have a visible heading or landmark, by adding
                            an accessible name to the parent container. When entering a
                            region with a name or a landmark, Narrator will read it out as <Bold>Context</Bold>.
                            Narrator users can control their <Bold>Context level</Bold>
                            in Settings.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            This is helpful in complicated UI with many similar elements,
                            where the grouping might be obvious to visual users, but not
                            screen reader users.
                        </Paragraph>
                    </RichTextBlock>
                </StackPanel>
                """,
            xaml: """
                <StackPanel Spacing="8">
                    <TextBlock Style="{ThemeResource CaptionTextBlockStyle}">
                        The sample below groups items using accessible names.
                        Screen readers will read this as users navigate between
                        different groups. To force read the current context in
                        Narrator, press Caps+/.
                    </TextBlock>
                    <TextBlock Style="{ThemeResource CaptionTextBlockStyle}">
                        Note how Narrator reads 'My albums' or 'Shared with me' if you
                        tab between the ListViews, and reads the additional context
                        'Album browser' when Caps+/ is pressed.
                    </TextBlock>
                    <StackPanel AutomationProperties.Name="Album browser">
                        <StackPanel AutomationProperties.Name="My albums">
                            <!--  These TextBlocks could reasonably be headings, too.  -->
                            <TextBlock Style="{ThemeResource BodyStrongTextBlockStyle}" Text="My albums"/>
                            <ListView>
                                <ListViewItem>Trip to Redmond</ListViewItem>
                                <ListViewItem>Visiting Ben</ListViewItem>
                            </ListView>
                        </StackPanel>
                        <StackPanel AutomationProperties.Name="Shared with me">
                            <TextBlock Style="{ThemeResource BodyStrongTextBlockStyle}" Text="Shared with me"/>
                            <ListView>
                                <ListViewItem>Valeria's cat</ListViewItem>
                                <ListViewItem>Paul's winter vacation</ListViewItem>
                                <ListViewItem>Cool street photography</ListViewItem>
                            </ListView>
                        </StackPanel>
                    </StackPanel>
                </StackPanel>
                """)
    }
}
