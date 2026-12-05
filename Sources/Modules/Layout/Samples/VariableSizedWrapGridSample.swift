import ControlsModule
import RsUI
import WinUI

/// VariableSizedWrapGrid 的示例，对应上游 Samples/VariableSizedWrapGrid/VariableSizedWrapGridPage.xaml。
/// 上游从单选项的 Tag 解析出 Orientation，这里按下标取。
enum VariableSizedWrapGridSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            control()
        ]
    }

    private static func control() -> ControlExample {
        let orientation = RadioButtons()
        orientation.header = "Orientation"
        for title in ["Horizontal", "Vertical"] {
            let button = RadioButton()
            button.content = title
            orientation.items.append(button)
        }
        orientation.selectedIndex = 1
        return ControlExample(
            header: tr("A VariableSizedWrapGrid control."),
            xaml: """
                <VariableSizedWrapGrid
                    Width="400"
                    ItemHeight="44"
                    ItemWidth="44"
                    MaximumRowsOrColumns="3">
                    <Rectangle Fill="Red"/>
                    <Rectangle Height="80" Fill="Blue" VariableSizedWrapGrid.RowSpan="2"/>
                    <Rectangle Width="80" Fill="Green" VariableSizedWrapGrid.ColumnSpan="2"/>
                    <Rectangle Width="80" Height="80" Fill="Yellow" VariableSizedWrapGrid.ColumnSpan="2"
                               VariableSizedWrapGrid.RowSpan="2"/>
                </VariableSizedWrapGrid>
                """,
            swift: #"""
                let grid = try XamlReader.load(xaml) as! VariableSizedWrapGrid

                let orientation = RadioButtons()
                orientation.header = "Orientation"
                for title in ["Horizontal", "Vertical"] {
                    let button = RadioButton()
                    button.content = title
                    orientation.items.append(button)
                }
                orientation.selectedIndex = 1
                orientation.selectionChanged.addHandler { sender, _ in
                    grid.orientation = (sender as! RadioButtons).selectedIndex == 0 ? .horizontal : .vertical
                }
                """#,
            options: orientation,
            wire: { root in
                let grid = root as! VariableSizedWrapGrid
                orientation.selectionChanged.addHandler { sender, _ in
                    grid.orientation = (sender as! RadioButtons).selectedIndex == 0 ? .horizontal : .vertical
                }
            })
    }
}
