import ControlsModule
import Foundation
import RsUI
import WinUI
import WindowsFoundation

/// 本库自己的说明页，上游没有对应页面：把上游示例里的 XAML 写法搬进 Swift 时要改的地方。
/// 演示区的 XAML 就是展示给读者看的源码，其中的文字保持英文（同其他页面的 XAML 文字）；说明文字经 localized 取译文。
enum XamlInSwiftSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("Load markup and find its elements"),
                prose: localized(
                    """
                    <StackPanel MaxWidth="1064" HorizontalAlignment="Left" Spacing="12">
                        <RichTextBlock>
                            <Paragraph>{x:Tr XamlReader.load parses the markup when it runs and returns the root element. A mistake in the markup is thrown at that moment, not by the build; this gallery treats it as fatal.}</Paragraph>
                            <Paragraph>{x:Tr Look up the elements you need with findName and cast the Any? it answers with, then connect events with addHandler. Name and x:Name both only register a name for it: nothing stands in for x:Class or for the fields a C# project generates.}</Paragraph>
                            <Paragraph>{x:Tr A control keeps its handlers alive, and a handler keeps alive what it captures. One that captures the control it is attached to, or an ancestor of it, leaks that subtree when the page closes: take the control from the sender argument instead.}</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """),
                xaml: """
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <TextBox Name="Name" Width="240" VerticalAlignment="Center" PlaceholderText="Your name"/>
                        <Button Name="Greet" Content="Greet" VerticalAlignment="Center"/>
                        <TextBlock Name="Greeting" VerticalAlignment="Center"/>
                    </StackPanel>
                    """,
                swift: """
                    let root = try XamlReader.load(xaml) as! StackPanel
                    let name = try root.findName("Name") as! TextBox
                    let greet = try root.findName("Greet") as! Button
                    let greeting = try root.findName("Greeting") as! TextBlock

                    greet.click.addHandler { _, _ in
                        greeting.text = "Hello, \\(name.text)!"
                    }
                    """,
                wire: { root in
                    let name = try root.findName("Name") as! TextBox
                    let greet = try root.findName("Greet") as! Button
                    let greeting = try root.findName("Greeting") as! TextBlock
                    greet.click.addHandler { _, _ in
                        greeting.text = tr("Hello, %@!").replacingOccurrences(of: "%@", with: name.text)
                    }
                }),
            ControlExample(
                header: tr("What a binding can reach"),
                prose: localized(
                    """
                    <StackPanel MaxWidth="1064" HorizontalAlignment="Left" Spacing="12">
                        <RichTextBlock>
                            <Paragraph>{x:Tr A binding with a property path needs XAML type information about the object it reads. Markup elements have it: the middle line below binds to the TextBox above and follows it, in both directions when the mode is TwoWay. Swift objects do not: the last line gets a Swift object as its DataContext and stays empty, without an error. x:Bind, which the C# compiler turns into code, does not exist here at all.}</Paragraph>
                            <Paragraph>{x:Tr Do what the binding would have done: update the target in the handler of the source. The Binding page shows this for view models and lists.}</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """),
                xaml: """
                    <StackPanel Spacing="8">
                        <TextBox Name="Source" Text="Hello" Width="240" HorizontalAlignment="Left"/>

                        <StackPanel Orientation="Horizontal" Spacing="4">
                            <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" Text="Bound to the TextBox above:"/>
                            <TextBlock Text="{Binding Text, ElementName=Source}"/>
                        </StackPanel>

                        <StackPanel Orientation="Horizontal" Spacing="4">
                            <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" Text="Bound to a property of a Swift object:"/>
                            <TextBlock Name="IntoObject" Text="{Binding Name}"/>
                        </StackPanel>
                    </StackPanel>
                    """,
                swift: """
                    final class Note {
                        let name = "Buy milk"
                    }

                    // The second TextBlock follows the TextBox: both are markup elements, so the binding can read it.
                    // The third reads Name on its DataContext; the Swift object set here gives it nothing to show.
                    (try root.findName("IntoObject") as! TextBlock).dataContext = Note()
                    """,
                wire: { root in
                    (try root.findName("IntoObject") as! TextBlock).dataContext = Note()
                }),
            ControlExample(
                header: tr("Resources live in the markup"),
                prose: localized(
                    """
                    <StackPanel MaxWidth="1064" HorizontalAlignment="Left" Spacing="12">
                        <RichTextBlock>
                            <Paragraph>{x:Tr There is no App.xaml. A string sees two places: the resources defined in itself, and the application dictionary with WinUI's built-in resources. The lookup happens while the string loads, so a key that lives in another string, or in the element this one is inserted into, is not found and loading fails.}</Paragraph>
                            <Paragraph>{x:Tr Elements created in code can use WinUI's named styles as well: read them from the application dictionary with resources.lookup.}</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """),
                xaml: """
                    <StackPanel xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Spacing="8">
                        <StackPanel.Resources>
                            <SolidColorBrush x:Key="SampleBrush" Color="#0078D4"/>
                            <Style x:Key="Code" TargetType="TextBlock">
                                <Setter Property="FontFamily" Value="Consolas"/>
                                <Setter Property="Foreground" Value="{StaticResource SampleBrush}"/>
                            </Style>
                        </StackPanel.Resources>
                        <TextBlock Style="{StaticResource Code}" Text="Brush and style come from the Resources of this string"/>
                        <TextBlock Name="FromCode"/>
                    </StackPanel>
                    """,
                swift: """
                    let root = try XamlReader.load(xaml) as! StackPanel
                    let fromCode = try root.findName("FromCode") as! TextBlock

                    // WinUI's named styles are not in this string, but they are in the application dictionary.
                    fromCode.style = Application.current.resources.lookup("SubtitleTextBlockStyle") as! Style
                    """,
                wire: { root in
                    let fromCode = try root.findName("FromCode") as! TextBlock
                    fromCode.style = Application.current.resources.lookup("SubtitleTextBlockStyle") as? Style
                    fromCode.text = tr("SubtitleTextBlockStyle, read with resources.lookup and set in code")
                }),
            ControlExample(
                header: tr("Set the first state yourself"),
                prose: localized(
                    """
                    <StackPanel MaxWidth="1064" HorizontalAlignment="Left" Spacing="12">
                        <RichTextBlock>
                            <Paragraph>{x:Tr Upstream's samples set only the markup value: compiled XAML connects the handlers before it applies the first values, so they see IsChecked change. Here the markup is parsed first and the handlers come after, so the first change goes unheard. Give the elements that depend on it a first value as well, as the second check box does.}</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """),
                xaml: """
                    <StackPanel Spacing="4">
                        <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" Text="State set in the handler only"/>
                        <StackPanel Orientation="Horizontal" Spacing="8">
                            <CheckBox Name="OnlyHandler" IsChecked="True" MinWidth="0"/>
                            <TextBlock Name="OnlyHandlerState" VerticalAlignment="Center"/>
                        </StackPanel>

                        <TextBlock Margin="0,8,0,0" Foreground="{ThemeResource TextFillColorSecondaryBrush}"
                                   Text="State set in the handler and in the markup"/>
                        <StackPanel Orientation="Horizontal" Spacing="8">
                            <CheckBox Name="WithMarkup" IsChecked="True" MinWidth="0"/>
                            <TextBlock Name="WithMarkupState" Text="Checked" VerticalAlignment="Center"/>
                        </StackPanel>
                    </StackPanel>
                    """,
                swift: """
                    let onlyHandler = try root.findName("OnlyHandler") as! CheckBox
                    let onlyHandlerState = try root.findName("OnlyHandlerState") as! TextBlock
                    let withMarkup = try root.findName("WithMarkup") as! CheckBox
                    let withMarkupState = try root.findName("WithMarkupState") as! TextBlock

                    for (box, state) in [(onlyHandler, onlyHandlerState), (withMarkup, withMarkupState)] {
                        box.click.addHandler { sender, _ in
                            state.text = (sender as! CheckBox).isChecked == true ? "Checked" : "Unchecked"
                        }
                    }

                    // IsChecked="True" was applied while the markup was parsed, before these handlers existed.
                    // onlyHandlerState is still empty; withMarkupState started as "Checked".
                    """,
                wire: { root in
                    let states: [(CheckBox, TextBlock)] = try [("OnlyHandler", "OnlyHandlerState"), ("WithMarkup", "WithMarkupState")].map {
                        (try root.findName($0.0) as! CheckBox, try root.findName($0.1) as! TextBlock)
                    }
                    for (box, state) in states {
                        box.click.addHandler { sender, _ in
                            state.text = (sender as! CheckBox).isChecked == true ? "Checked" : "Unchecked"
                        }
                    }
                }),
            ControlExample(
                header: tr("Run visual states from code"),
                prose: localized(
                    """
                    <StackPanel MaxWidth="1064" HorizontalAlignment="Left" Spacing="12">
                        <RichTextBlock>
                            <Paragraph>{x:Tr goToElementStateCore fails on markup loaded from a string (it throws E_UNEXPECTED here), so a state does not switch itself. Reach the states with VisualStateManager.getVisualStateGroups and run the storyboard of the state you enter, stopping the one you leave, as this example does. State triggers such as AdaptiveTrigger are evaluated on a UserControl only, so wrap markup that relies on them in one.}</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """),
                xaml: """
                    <Grid xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" ColumnDefinitions="Auto,Auto" ColumnSpacing="24">
                        <Ellipse Name="Lamp" Width="48" Height="48" Fill="#FFD700" VerticalAlignment="Center"/>
                        <StackPanel Grid.Column="1" Spacing="8" VerticalAlignment="Center">
                            <Button Name="Dim" Content="Dim"/>
                            <Button Name="Bright" Content="Bright"/>
                        </StackPanel>

                        <VisualStateManager.VisualStateGroups>
                            <VisualStateGroup x:Name="Brightness">
                                <VisualState x:Name="DimState">
                                    <Storyboard>
                                        <DoubleAnimation Storyboard.TargetName="Lamp" Storyboard.TargetProperty="Opacity"
                                                         To="0.2" Duration="0:0:0.3"/>
                                    </Storyboard>
                                </VisualState>
                                <VisualState x:Name="BrightState">
                                    <Storyboard>
                                        <DoubleAnimation Storyboard.TargetName="Lamp" Storyboard.TargetProperty="Opacity"
                                                         To="1" Duration="0:0:0.3"/>
                                    </Storyboard>
                                </VisualState>
                            </VisualStateGroup>
                        </VisualStateManager.VisualStateGroups>
                    </Grid>
                    """,
                swift: """
                    let states = try VisualStateManager.getVisualStateGroups(root).getAt(0)!.states!

                    let show = { (name: String) in
                        for index in 0..<states.count {
                            guard let state = states.getAt(UInt32(index)) else { continue }
                            // Run the storyboard of the state being entered, stop the other one.
                            if state.name == name { try? state.storyboard?.begin() } else { try? state.storyboard?.stop() }
                        }
                    }

                    (try root.findName("Dim") as! Button).click.addHandler { _, _ in show("DimState") }
                    (try root.findName("Bright") as! Button).click.addHandler { _, _ in show("BrightState") }
                    """,
                wire: { root in
                    let states = try VisualStateManager.getVisualStateGroups(root).getAt(0)!.states!
                    let show = { (name: String) in
                        for index in 0..<states.count {
                            guard let state = states.getAt(UInt32(index)) else { continue }
                            if state.name == name { try? state.storyboard?.begin() } else { try? state.storyboard?.stop() }
                        }
                    }
                    let dim = try root.findName("Dim") as! Button
                    let bright = try root.findName("Bright") as! Button
                    dim.click.addHandler { _, _ in show("DimState") }
                    bright.click.addHandler { _, _ in show("BrightState") }
                }),
            ControlExample(
                header: tr("Give images a URI"),
                prose: localized(
                    """
                    <StackPanel MaxWidth="1064" HorizontalAlignment="Left" Spacing="12">
                        <RichTextBlock>
                            <Paragraph>{x:Tr An Image needs an ImageSource that carries a URI, not a file name. BitmapImage takes a Uri: a file URL for a file on disk, or ms-appx:/// for a file in the root of an installed MSIX package. Upstream's ms-appx paths do not reach a SwiftPM bundle, and a bare path is not a URI.}</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """),
                xaml: """
                    <StackPanel Orientation="Horizontal" Spacing="16">
                        <Image Name="Photo" Width="200" Stretch="Uniform"/>
                        <TextBlock Name="Address" MaxWidth="360" VerticalAlignment="Center" TextWrapping="Wrap" FontFamily="Consolas"/>
                    </StackPanel>
                    """,
                swift: """
                    // A file URL while the app runs unpackaged; ms-appx:/// once it is installed.
                    let uri = sampleImageURI("LandscapeImage1")
                    let photo = try root.findName("Photo") as! Image
                    photo.source = BitmapImage(uri)
                    try root.textBlock("Address").text = uri.absoluteUri   // the address, shown beside the photo
                    """,
                wire: { root in
                    let uri = sampleImageURI("LandscapeImage1")
                    (try root.findName("Photo") as! Image).source = BitmapImage(uri)
                    root.textBlock("Address").text = uri.absoluteUri
                }),
            ControlExample(
                header: tr("Show a dialog from code"),
                prose: localized(
                    """
                    <StackPanel MaxWidth="1064" HorizontalAlignment="Left" Spacing="12">
                        <RichTextBlock>
                            <Paragraph>{x:Tr A ContentDialog created in code needs two things before ShowAsync: xamlRoot, which names the window it belongs to and without which ShowAsync throws in a desktop app, and a requestedTheme taken from the element that opens it, because the popup layer does not follow the app theme.}</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """),
                xaml: """
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <Button Name="Show" Content="Show dialog"/>
                        <TextBlock Name="Result" VerticalAlignment="Center"/>
                    </StackPanel>
                    """,
                swift: """
                    let result = try root.findName("Result") as! TextBlock
                    let show = try root.findName("Show") as! Button

                    show.click.addHandler { sender, _ in
                        let button = sender as! Button
                        let dialog = ContentDialog()
                        dialog.title = "Hello from Swift"
                        dialog.content = "This ContentDialog was created in code."
                        dialog.closeButtonText = "Close"
                        dialog.xamlRoot = button.xamlRoot
                        dialog.requestedTheme = button.actualTheme

                        Task {
                            _ = try? await dialog.showAsync().get()   // resumes when the dialog has closed
                            result.text = "Closed"
                        }
                    }
                    """,
                wire: { root in
                    let result = try root.findName("Result") as! TextBlock
                    let show = try root.findName("Show") as! Button
                    show.click.addHandler { sender, _ in
                        let button = sender as! Button
                        let dialog = ContentDialog()
                        dialog.title = tr("Hello from Swift")
                        dialog.content = tr("This ContentDialog was created in code.")
                        dialog.closeButtonText = tr("Close")
                        dialog.xamlRoot = button.xamlRoot
                        dialog.requestedTheme = button.actualTheme

                        Task {
                            _ = try? await dialog.showAsync().get()
                            result.text = tr("Closed")
                        }
                    }
                }),
        ]
    }

    private final class Note {
        let name = "Buy milk"
    }
}
