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
                    docs: [
                        (
                            title: "ResourceDictionary and XAML resource references",
                            url: "https://learn.microsoft.com/windows/apps/develop/platform/xaml/xaml-resource-dictionary"
                        ),
                        (
                            title: "ResourceDictionary - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.resourcedictionary"
                        ),
                        (title: "XAML theme resources", url: "https://learn.microsoft.com/windows/apps/develop/platform/xaml/xaml-theme-resources"),
                    ],
                    isNew: true,
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "XamlStyles",
                    image: "CodeTagIcon",
                    tags: ["Setter", "BasedOn", "implicit style", "default style"],
                    apiNamespace: "Microsoft.UI.Xaml",
                    baseClasses: ["Object", "DependencyObject"],
                    docs: [
                        (title: "Style - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.style"),
                        (title: "XAML styles", url: "https://learn.microsoft.com/windows/apps/develop/platform/xaml/xaml-styles"),
                    ],
                    isNew: true,
                    examples: { _ in [] },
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
                    docs: [
                        (title: "Data binding", url: "https://learn.microsoft.com/windows/apps/develop/data-binding"),
                        (title: "{x:Bind} markup extension", url: "https://learn.microsoft.com/windows/apps/develop/platform/xaml/x-bind-markup-extension"),
                        (title: "{Binding} markup extension", url: "https://learn.microsoft.com/windows/apps/develop/platform/xaml/binding-markup-extension"),
                        (title: "Binding - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.data.binding"),
                        (
                            title: "IValueConverter Interface - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.data.ivalueconverter"
                        ),
                    ],
                    isNew: true,
                    examples: { _ in [] },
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
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "FrameworkTemplate"],
                    docs: [
                        (title: "XAML Control Templates", url: "https://learn.microsoft.com/windows/apps/develop/platform/xaml/xaml-control-templates"),
                        (
                            title: "ControlTemplate - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.controltemplate"
                        ),
                        (title: "DataTemplate - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.datatemplate"),
                        (
                            title: "ItemsPanelTemplate - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.itemspaneltemplate"
                        ),
                    ],
                    isNew: true,
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "CustomUserControls",
                    image: "CustomControls",
                    tags: ["UserControl", "custom control", "reusable control"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "FrameworkElement", "Control"],
                    docs: [
                        (title: "Build XAML controls", url: "https://learn.microsoft.com/windows/apps/winui/winui3/xaml-templated-controls-winui-3"),
                        (title: "Control - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.control"),
                        (
                            title: "UserControl - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.usercontrol"
                        ),
                    ],
                    isNew: true,
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "CustomXamlConditionals",
                    image: "CodeTagIcon",
                    tags: ["IXamlCondition", "conditional XAML", "markup extension"],
                    apiNamespace: "Microsoft.UI.Xaml.Markup",
                    docs: [
                        (
                            title: "IXamlCondition - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.markup.ixamlcondition"
                        ),
                        (
                            title: "Create custom XAML conditions",
                            url: "https://learn.microsoft.com/windows/apps/develop/testing/conditional-xaml#create-custom-conditions"
                        ),
                    ],
                    isNew: true,
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "ScratchPad",
                    tags: ["playground", "sandbox", "test markup"],
                    docs: [
                        (title: "XamlReader - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.markup.xamlreader")
                    ],
                    examples: { _ in [] },
                ),
            ],
            to: .fundamentals, table: "FundamentalsModule")
    }
}
