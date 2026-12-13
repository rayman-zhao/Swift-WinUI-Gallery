import ControlsModule
import RsUI
import WinUI

/// TextBox 的示例，对应上游 Samples/TextBox/TextBoxPage.xaml。
enum TextBoxSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("A simple TextBox."),
                xaml: """
                    <TextBox AutomationProperties.Name="simple TextBox"/>
                    """),
            ControlExample(
                header: tr("A TextBox with a header and placeholder text."),
                xaml: """
                    <TextBox Header="Enter your name:" PlaceholderText="Name"/>
                    """),
            ControlExample(
                header: tr("A read-only TextBox with various properties set."),
                xaml: """
                    <TextBox AutomationProperties.Name="customized TextBox" CharacterSpacing="200" FontFamily="Arial" FontSize="24" FontStyle="Italic"
                             Foreground="#5178BE" IsReadOnly="True" Text="I am super excited to be here!"/>
                    """),
            ControlExample(
                header: tr("A multi-line TextBox with spell checking and custom selection highlight color."),
                xaml: """
                    <TextBox MinWidth="400" AcceptsReturn="True" AutomationProperties.Name="multi-line TextBox" IsSpellCheckEnabled="True"
                             SelectionHighlightColor="Green" TextWrapping="Wrap"/>
                    """),
        ]
    }
}
