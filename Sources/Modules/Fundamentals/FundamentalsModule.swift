import ControlsModule
import RsUI
import WinUI

public final class FundamentalsModule: @MainActor Module {
    public let id = "fundamentals"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "XamlResources",
                    image: "CodeTagIcon",
                    tags: [
                        "ResourceDictionary",
                        "StaticResource",
                        "ThemeResource",
                        "SetThemeResourceBinding",
                        "Resources",
                        "lightweight styling",
                    ],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "XamlStyles",
                    image: "CodeTagIcon",
                    tags: ["Setter", "BasedOn", "implicit style", "default style"],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "Binding",
                    image: "CodeTagIcon",
                    tags: [
                        "x:Bind",
                        "data binding",
                        "INotifyPropertyChanged",
                        "ObservableCollection",
                        "TwoWay",
                        "OneWay",
                        "DataContext",
                    ],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "Templates",
                    image: "CodeTagIcon",
                    tags: [
                        "ControlTemplate",
                        "DataTemplate",
                        "ItemTemplate",
                        "DataTemplateSelector",
                        "DataTemplateElementFactory",
                    ],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "CustomUserControls",
                    image: "CustomControls",
                    tags: ["UserControl", "custom control", "reusable control"],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "CustomXamlConditionals",
                    image: "CodeTagIcon",
                    tags: ["IXamlCondition", "conditional XAML", "markup extension"],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(id: "ScratchPad", tags: ["playground", "sandbox", "test markup"], sample: { Grid() }),
            ],
            to: .fundamentals, table: "FundamentalsModule")
    }
}
