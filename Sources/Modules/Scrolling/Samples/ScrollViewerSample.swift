import ControlsModule
import RsUI
import WinUI

/// ScrollViewer 的示例，对应上游 Samples/ScrollViewer/ScrollViewerPage.xaml。
/// 选项里的缩放滑块和 ScrollViewer 互相更新（上游是双向绑定）：viewChanged 的处理器持有滑块，滑块的处理器经选项栏的
/// DataContext 取得 ScrollViewer——挂在控件自身事件上的处理器不能捕获它，两个处理器互相捕获对方的控件同样成环。
/// 选项的初始值（Enabled / Auto）写在示例 XAML 上，同上游展示的示例文本：XamlReader 加载选项栏时处理器还没挂上，标记里的
/// SelectedIndex 不会触发 selectionChanged（上游的编译 XAML 在 InitializeComponent 里就触发），不写的话水平滚动停在
/// 控件默认的 Disabled，与选项显示的不一致。
enum ScrollViewerSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [contentInside()]
    }

    private static func contentInside() -> ControlExample {
        let options: Grid = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("Content inside of a ScrollViewer."),
            xaml: """
                <!-- There's a known issue with zooming where we get into a layout cycle if we specify a height but not a width.
                     As a workaround for now, set an explicit height/width to match the natural size of the image. -->
                <ScrollViewer
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    Name="ScrollViewerControl"
                    Width="400"
                    Height="266"
                    HorizontalAlignment="Left"
                    VerticalAlignment="Top"
                    IsTabStop="True"
                    IsVerticalScrollChainingEnabled="True"
                    HorizontalScrollMode="Enabled"
                    VerticalScrollMode="Enabled"
                    HorizontalScrollBarVisibility="Auto"
                    VerticalScrollBarVisibility="Auto"
                    ZoomMode="Enabled">
                    <Image
                        Name="Cliff"
                        HorizontalAlignment="Left"
                        VerticalAlignment="Top"
                        AutomationProperties.Name="cliff"
                        Stretch="None"/>
                </ScrollViewer>
                """,
            swift: """
                let scrollViewer = try XamlReader.load(xaml) as! ScrollViewer
                let zoomMode: ComboBox = options.requireElement("ZoomMode")
                let zoomSlider: Slider = options.requireElement("ZoomSlider")
                let horizontalScrollMode: ComboBox = options.requireElement("HorizontalScrollMode")
                let verticalScrollMode: ComboBox = options.requireElement("VerticalScrollMode")
                let horizontalScrollBarVisibility: ComboBox = options.requireElement("HorizontalScrollBarVisibility")
                let verticalScrollBarVisibility: ComboBox = options.requireElement("VerticalScrollBarVisibility")

                scrollViewer.image("Cliff").source = sampleImage("cliff")

                // Zoom to 400% at start
                try? scrollViewer.zoomToFactor(4)

                // Each enum's values follow the order of the items listed in its combo box
                zoomMode.selectionChanged.addHandler { sender, _ in
                    let zoomEnabled = (sender as! ComboBox).selectedIndex == 1
                    scrollViewer.zoomMode = zoomEnabled ? .enabled : .disabled
                    zoomSlider.isEnabled = zoomEnabled
                    if !zoomEnabled { try? scrollViewer.zoomToFactor(2) }
                }

                // Upstream binds the slider's value to the ScrollViewer's zoom factor both ways. The ScrollViewer is the
                // options' DataContext so that the slider's handler reaches it without capturing it: two handlers capturing
                // each other's control would keep both alive after the page is gone.
                options.dataContext = scrollViewer
                zoomSlider.valueChanged.addHandler { sender, _ in
                    let slider = sender as! Slider
                    _ = try? (slider.dataContext as! ScrollViewer).changeView(nil, nil, Float(slider.value))
                }
                scrollViewer.viewChanged.addHandler { sender, args in
                    // Zooming with Ctrl+wheel moves the slider as well
                    guard let args, !args.isIntermediate else { return }
                    zoomSlider.value = Double((sender as! ScrollViewer).zoomFactor)
                }

                horizontalScrollMode.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollMode] = [.disabled, .enabled, .auto]
                    scrollViewer.horizontalScrollMode = values[Int((sender as! ComboBox).selectedIndex)]
                }
                verticalScrollMode.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollMode] = [.disabled, .enabled, .auto]
                    scrollViewer.verticalScrollMode = values[Int((sender as! ComboBox).selectedIndex)]
                }
                horizontalScrollBarVisibility.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollBarVisibility] = [.disabled, .auto, .hidden, .visible]
                    scrollViewer.horizontalScrollBarVisibility = values[Int((sender as! ComboBox).selectedIndex)]
                }
                verticalScrollBarVisibility.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollBarVisibility] = [.disabled, .auto, .hidden, .visible]
                    scrollViewer.verticalScrollBarVisibility = values[Int((sender as! ComboBox).selectedIndex)]
                }
                """,
            options: options,
            wire: { root in
                let scrollViewer = root as! ScrollViewer
                let zoomMode: ComboBox = options.requireElement("ZoomMode")
                let zoomSlider: Slider = options.requireElement("ZoomSlider")
                let horizontalScrollMode: ComboBox = options.requireElement("HorizontalScrollMode")
                let verticalScrollMode: ComboBox = options.requireElement("VerticalScrollMode")
                let horizontalScrollBarVisibility: ComboBox = options.requireElement("HorizontalScrollBarVisibility")
                let verticalScrollBarVisibility: ComboBox = options.requireElement("VerticalScrollBarVisibility")

                scrollViewer.image("Cliff").source = sampleImage("cliff")

                try? scrollViewer.zoomToFactor(4)

                zoomMode.selectionChanged.addHandler { sender, _ in
                    let zoomEnabled = (sender as! ComboBox).selectedIndex == 1
                    scrollViewer.zoomMode = zoomEnabled ? .enabled : .disabled
                    zoomSlider.isEnabled = zoomEnabled
                    if !zoomEnabled { try? scrollViewer.zoomToFactor(2) }
                }

                options.dataContext = scrollViewer
                zoomSlider.valueChanged.addHandler { sender, _ in
                    let slider = sender as! Slider
                    _ = try? (slider.dataContext as! ScrollViewer).changeView(nil, nil, Float(slider.value))
                }
                scrollViewer.viewChanged.addHandler { sender, args in
                    guard let args, !args.isIntermediate else { return }
                    zoomSlider.value = Double((sender as! ScrollViewer).zoomFactor)
                }

                horizontalScrollMode.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollMode] = [.disabled, .enabled, .auto]
                    scrollViewer.horizontalScrollMode = values[Int((sender as! ComboBox).selectedIndex)]
                }
                verticalScrollMode.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollMode] = [.disabled, .enabled, .auto]
                    scrollViewer.verticalScrollMode = values[Int((sender as! ComboBox).selectedIndex)]
                }
                horizontalScrollBarVisibility.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollBarVisibility] = [.disabled, .auto, .hidden, .visible]
                    scrollViewer.horizontalScrollBarVisibility = values[Int((sender as! ComboBox).selectedIndex)]
                }
                verticalScrollBarVisibility.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollBarVisibility] = [.disabled, .auto, .hidden, .visible]
                    scrollViewer.verticalScrollBarVisibility = values[Int((sender as! ComboBox).selectedIndex)]
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <Grid
            xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
            xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
            MinWidth="200"
            ColumnDefinitions="Auto, *"
            RowDefinitions="Auto, Auto, Auto, Auto, Auto, Auto, Auto, Auto">

            <TextBlock Margin="0,0,10,0" VerticalAlignment="Center" Text="ZoomMode" />

            <ComboBox
                Name="ZoomMode"
                Grid.Column="1"
                HorizontalAlignment="Stretch"
                AutomationProperties.Name="zoom mode"
                SelectedIndex="1">
                <ComboBoxItem>Disabled</ComboBoxItem>
                <ComboBoxItem>Enabled</ComboBoxItem>
            </ComboBox>

            <Slider
                Name="ZoomSlider"
                Grid.Row="1"
                Grid.ColumnSpan="2"
                Margin="0,10,0,0"
                Header="Zoom"
                IsEnabled="True"
                Maximum="10"
                Minimum="0.1"
                Value="4" />

            <TextBlock Grid.Row="2" Grid.ColumnSpan="2" Margin="0,12" HorizontalAlignment="Center" Text="ScrollMode" />

            <TextBlock Grid.Row="3" Margin="0,0,10,0" VerticalAlignment="Center" Text="Horizontal" />

            <ComboBox
                Name="HorizontalScrollMode"
                Grid.Row="3"
                Grid.Column="1"
                HorizontalAlignment="Stretch"
                AutomationProperties.Name="horizontal scroll mode"
                SelectedIndex="1">
                <ComboBoxItem>Disabled</ComboBoxItem>
                <ComboBoxItem>Enabled</ComboBoxItem>
                <ComboBoxItem>Auto</ComboBoxItem>
            </ComboBox>

            <TextBlock Grid.Row="4" Margin="0,8,10,0" VerticalAlignment="Center" Text="Vertical" />

            <ComboBox
                Name="VerticalScrollMode"
                Grid.Row="4"
                Grid.Column="1"
                Margin="0,8,0,0"
                HorizontalAlignment="Stretch"
                AutomationProperties.Name="vertical scroll mode"
                SelectedIndex="1">
                <ComboBoxItem>Disabled</ComboBoxItem>
                <ComboBoxItem>Enabled</ComboBoxItem>
                <ComboBoxItem>Auto</ComboBoxItem>
            </ComboBox>

            <TextBlock Grid.Row="5" Grid.ColumnSpan="2" Margin="0,20,0,12" HorizontalAlignment="Center" Text="ScrollbarVisibility" />

            <TextBlock Grid.Row="6" Margin="0,0,10,0" VerticalAlignment="Center" Text="Horizontal" />

            <ComboBox
                Name="HorizontalScrollBarVisibility"
                Grid.Row="6"
                Grid.Column="1"
                HorizontalAlignment="Stretch"
                AutomationProperties.Name="horizontal scroll bar visibility"
                SelectedIndex="1">
                <ComboBoxItem>Disabled</ComboBoxItem>
                <ComboBoxItem>Auto</ComboBoxItem>
                <ComboBoxItem>Hidden</ComboBoxItem>
                <ComboBoxItem>Visible</ComboBoxItem>
            </ComboBox>

            <TextBlock Grid.Row="7" Margin="0,8,10,0" VerticalAlignment="Center" Text="Vertical" />

            <ComboBox
                Name="VerticalScrollBarVisibility"
                Grid.Row="7"
                Grid.Column="1"
                Margin="0,8,0,0"
                HorizontalAlignment="Stretch"
                AutomationProperties.Name="vertical scroll bar visibility"
                SelectedIndex="1">
                <ComboBoxItem>Disabled</ComboBoxItem>
                <ComboBoxItem>Auto</ComboBoxItem>
                <ComboBoxItem>Hidden</ComboBoxItem>
                <ComboBoxItem>Visible</ComboBoxItem>
            </ComboBox>
        </Grid>
        """
}
