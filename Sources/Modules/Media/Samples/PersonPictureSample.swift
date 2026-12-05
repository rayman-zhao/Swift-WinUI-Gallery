import ControlsModule
import Foundation
import RsUI
import WinUI
import WindowsFoundation

/// PersonPicture 的示例，对应上游 Samples/PersonPicture/PersonPicturePage.xaml。上游按三个单选框各自的 IsChecked 分支，这里按选中的下标。
enum PersonPictureSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            looks()
        ]
    }

    private static func looks() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("Select different looks for the person picture."),
            xaml: """
                <PersonPicture
                    Name="Person"
                    Height="300"
                    VerticalAlignment="Top"/>
                """,
            swift: """
                let person = try XamlReader.load(xaml) as! PersonPicture

                let profilePicture = BitmapImage()
                profilePicture.uriSource = Uri("https://learn.microsoft.com/windows/uwp/contacts-and-calendar/images/shoulder-tap-static-payload.png")
                // (profile picture, display name, initials); an unset value is nil or an empty string
                let looks = [(profilePicture, "", ""), (nil, "Jane Doe", ""), (nil, "", "SB")]

                let profileType = RadioButtons()
                profileType.header = "Profile type"
                for name in ["Profile Image", "Display Name", "Initials"] {
                    let button = RadioButton()
                    button.content = name
                    profileType.items.append(button)
                }
                profileType.selectedIndex = 0
                profileType.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as! RadioButtons).selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard looks.indices.contains(index) else { return }
                    person.profilePicture = looks[index].0
                    person.displayName = looks[index].1
                    person.initials = looks[index].2
                }
                """,
            options: options,
            wire: { root in
                let person = root as! PersonPicture
                let profilePicture = BitmapImage()
                profilePicture.uriSource = Uri("https://learn.microsoft.com/windows/uwp/contacts-and-calendar/images/shoulder-tap-static-payload.png")
                let looks: [(ImageSource?, String, String)] = [(profilePicture, "", ""), (nil, "Jane Doe", ""), (nil, "", "SB")]
                let profileType: RadioButtons = options.requireElement("ProfileType")
                profileType.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as! RadioButtons).selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard looks.indices.contains(index) else { return }
                    person.profilePicture = looks[index].0
                    person.displayName = looks[index].1
                    person.initials = looks[index].2
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <RadioButtons Name="ProfileType" Header="Profile type" SelectedIndex="0">
                <RadioButton Content="Profile Image"/>
                <RadioButton Content="Display Name"/>
                <RadioButton Content="Initials"/>
            </RadioButtons>
        </StackPanel>
        """
}
