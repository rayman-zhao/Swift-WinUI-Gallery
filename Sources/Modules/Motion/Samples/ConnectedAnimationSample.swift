import ControlsModule
import RsUI
import WinUI
import WindowsFoundation

/// 连接动画的示例，对应上游 Samples/ConnectedAnimation/ConnectedAnimationPage.xaml，示例页对应上游 SamplePages 的
/// CollectionPage / DetailedInfoPage / CardPage / SamplePage1 / SamplePage2 / ItemsRepeaterCollectionPage。
/// Frame.Navigate 激活的是内置的 Page（这个应用没有自己类型的元数据，同页面过渡页），页面内容在 navigated 事件里按导航参数给出：
/// -1 是列表页，其余是条目的序号。上游各页的 OnNavigatedTo / OnNavigatingFrom 对应 Frame 的 navigated / navigating 事件。
/// 交给 XAML 的条目（ListView 的条目式连接动画方法、ScrollIntoView）取向量自己的对象：XAML 按 COM 身份比对条目，
/// Swift 对象每次传进 WinRT 都是一个新身份（IVectorAny.item(at:) 的说明）。
/// 挂在 Frame 或页面内元素自身事件上的处理器从 sender 和视觉树找要用的对象、不捕获，否则成引用环。
enum ConnectedAnimationSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            collection(),
            cards(),
            simple(),
            repeater(),
        ]
    }

    /// 上游的示例 1：CollectionPage 点条目进 DetailedInfoPage，返回时动画回来。Frame 高 750、最小宽 500。
    private static func collection() -> ControlExample {
        ControlExample(
            header: tr("A connected animation between a list page and a detail page"),
            xaml: """
                <Frame
                    Name="ContentFrame"
                    Height="750"
                    MinWidth="500"/>
                """,
            swift: """
                let contentFrame = try XamlReader.load(xaml) as! Frame
                let data = CustomDataObject.getDataObjects()
                let itemsSource = single_threaded_observable_vector([])!
                var storedIndex: Int?

                // As in the page transitions sample, every navigation activates the built-in Page and the parameter says what to show:
                // -1 is the collection, anything else is the index of the item on the detail page.

                // CollectionPage
                let collection_ItemClick = { (collection: ListView, item: CustomDataObject) in
                    // Stash the clicked item for use later. We'll need it when we connect back from the detail page.
                    storedIndex = data.firstIndex { $0 === item }!
                    // XAML matches items by COM identity and a Swift object gets a new identity each time it crosses into
                    // WinRT, so the item handed back to XAML is the vector's own. The animation starts on the detail page.
                    collection.prepareConnectedAnimation("ForwardConnectedAnimation", itemsSource.item(at: storedIndex!), "Image")
                    try? frame.navigate(pageType, Int32(storedIndex!), SuppressNavigationTransitionInfo())
                }

                // CollectionPage, when we come back
                let collection_Loaded = { (collection: ListView) in
                    guard let index = storedIndex else { return }
                    // If the connected item appears outside the viewport, scroll it into view.
                    collection.scrollIntoView(itemsSource.item(at: index))
                    collection.updateLayout()

                    // Play the second connected animation. Use the Direct configuration to go back.
                    let animation = ConnectedAnimationService.getForCurrentView().getAnimation("BackConnectedAnimation")!
                    animation.configuration = DirectConnectedAnimationConfiguration()
                    _ = try? await collection.tryStartConnectedAnimationAsync(animation, itemsSource.item(at: index), "Image")

                    collection.focus(.programmatic)
                }

                // DetailedInfoPage
                let detailedInfoPage_OnNavigatedTo = {
                    // Connected animation + coordinated animation
                    let imageAnimation = ConnectedAnimationService.getForCurrentView().getAnimation("ForwardConnectedAnimation")
                    imageAnimation?.tryStart(detailedImage, ElementList([coordinatedPanel]))
                }
                let detailedInfoPage_OnNavigatingFrom = {
                    // Create connected animation back to collection page.
                    ConnectedAnimationService.getForCurrentView().prepareToAnimate("BackConnectedAnimation", detailedImage)
                }
                """,
            wire: { root in
                let frame = root as! Frame
                let data = CustomDataObject.getDataObjects()
                let source = items(data)
                var storedIndex: Int?
                wireBackAnimationPreparation(frame)
                frame.navigated.addHandler { _, args in
                    guard let args, let page = args.content as? WinUI.Page else { return }
                    let isBack = args.navigationMode == .back && storedIndex != nil
                    if let index = boxedInt32(args.parameter), index >= 0 {
                        showDetailPage(page, item: data[Int(index)])
                        return
                    }

                    // CollectionPage
                    let collection: ListView = App.context.requireXaml(withString: collectionXAML)
                    page.content = collection
                    collection.itemsSource = source
                    collection.prepareContainers { item, root in
                        guard let item = item as? CustomDataObject else { return }
                        fill(item, in: root)
                        try? AutomationProperties.setName(root, item.title)
                        // 上游 TextBlock_IsTextTrimmedChanged：被截断的描述在工具提示里显示全文。
                        let description = root.textBlock("Description")
                        description.whenFirstPrepared {
                            description.isTextTrimmedChanged.addHandler { sender, _ in
                                guard let description = sender as? TextBlock else { return }
                                try? ToolTipService.setToolTip(description, description.isTextTrimmed ? description.text : "")
                            }
                        }
                    }
                    collection.itemClick.addHandler { sender, args in
                        guard let collection = sender as? ListView, let item = args?.clickedItem as? CustomDataObject,
                            let frame = ancestor(Frame.self, of: collection),
                            let index = data.firstIndex(where: { $0 === item })
                        else { return }
                        storedIndex = index
                        _ = try? collection.prepareConnectedAnimation("ForwardConnectedAnimation", source?.item(at: index), "Image")
                        try? frame.navigate(samplePageType, Int32(index), SuppressNavigationTransitionInfo())
                    }

                    // CollectionPage.Loaded：回到列表页时播放返回动画，焦点落在列表上。
                    collection.loaded.addHandler { sender, _ in
                        guard let collection = sender as? ListView else { return }
                        defer { try? collection.focus(.programmatic) }
                        guard isBack, let index = storedIndex,
                            let animation = try? ConnectedAnimationService.getForCurrentView().getAnimation(
                                "BackConnectedAnimation")
                        else { return }
                        try? collection.scrollIntoView(source?.item(at: index))
                        try? collection.updateLayout()
                        animation.configuration = DirectConnectedAnimationConfiguration()
                        Task {
                            _ = try? await collection.tryStartConnectedAnimationAsync(
                                animation, source?.item(at: index), "Image"
                            ).get()
                        }
                    }
                }
                try? frame.navigate(samplePageType, Int32(-1), SuppressNavigationTransitionInfo())
            })
    }

    /// 上游的示例 2：CardPage。点击卡片，卡片飞进同一页上的详情面板；关闭时飞回。这一页不导航，内容直接放进 Frame。
    private static func cards() -> ControlExample {
        ControlExample(
            header: tr("A connected animation between elements on the same page"),
            xaml: cardPageXAML,
            swift: """
                let itemsSource = single_threaded_observable_vector([])!

                // Open: the card is the source, the detail panel the destination.
                // XAML matches items by COM identity and a Swift object gets a new identity each time it crosses into
                // WinRT, so the item handed back to XAML is the vector's own.
                storedIndex = data.firstIndex { $0 === clickedItem }!
                let animation = collection.prepareConnectedAnimation("forwardAnimation", itemsSource.item(at: storedIndex!), "ConnectedElement")
                smokeGrid.visibility = .visible
                animation?.tryStart(destinationElement)

                // Close: the detail panel is the source, the card the destination.
                // The panel is removed from the smoke layer while it flies, and put back when the animation completes.
                let animation = ConnectedAnimationService.getForCurrentView().prepareToAnimate("backwardsAnimation", destinationElement)
                smokeGrid.children.remove(destinationElement)
                animation.completed.addHandler { _, _ in
                    smokeGrid.visibility = .collapsed
                    smokeGrid.children.append(destinationElement)
                }
                collection.scrollIntoView(itemsSource.item(at: storedIndex!))
                collection.updateLayout()
                animation.configuration = DirectConnectedAnimationConfiguration()
                _ = try? await collection.tryStartConnectedAnimationAsync(animation, itemsSource.item(at: storedIndex!), "ConnectedElement")
                """,
            wire: { root in
                let collection: GridView = root.requireElement("Collection")
                let data = CustomDataObject.getDataObjects(includeAllItems: true)
                let source = items(data)
                var storedIndex: Int?
                collection.itemsSource = source
                collection.prepareContainers { item, root in
                    guard let item = item as? CustomDataObject else { return }
                    fill(item, in: root)
                    try? AutomationProperties.setName(root, item.title)
                }
                collection.itemClick.addHandler { sender, args in
                    // 上游 TipsGrid_ItemClick。列表在根 Grid 里，处理器从 sender 找根，不捕获它。
                    guard let collection = sender as? GridView, let item = args?.clickedItem as? CustomDataObject,
                        let grid = collection.parent as? Grid,
                        let index = data.firstIndex(where: { $0 === item })
                    else { return }
                    let smokeGrid: Grid = grid.requireElement("SmokeGrid")
                    let destinationElement: Grid = grid.requireElement("DestinationElement")
                    (grid.requireElement("DetailImage") as Image).source = sampleImage(item.imageLocation)
                    grid.textBlock("DetailTitle").text = item.title
                    grid.textBlock("DetailDescription").text = item.description
                    storedIndex = index
                    smokeGrid.visibility = .visible
                    try? collection.prepareConnectedAnimation(
                        "forwardAnimation", source?.item(at: index), "ConnectedElement")?.tryStart(destinationElement)
                }
                let closeButton: Button = root.requireElement("CloseButton")
                closeButton.click.addHandler { sender, _ in
                    // 上游 BackButton_Click。关闭按钮在详情面板里、面板在遮罩里，都从 sender 向上取，不捕获它们。
                    guard let destinationElement = (sender as? FrameworkElement)?.parent as? Grid,
                        let smokeGrid = destinationElement.parent as? Grid,
                        let grid = smokeGrid.parent as? Grid,
                        let index = storedIndex,
                        let animation = try? ConnectedAnimationService.getForCurrentView().prepareToAnimate(
                            "backwardsAnimation", destinationElement)
                    else { return }
                    let collection: GridView = grid.requireElement("Collection")
                    if let childIndex = smokeGrid.children.firstIndex(of: destinationElement) {
                        smokeGrid.children.removeAt(UInt32(childIndex))
                    }
                    animation.completed.addHandler { _, _ in
                        smokeGrid.visibility = .collapsed
                        smokeGrid.children.append(destinationElement)
                    }
                    try? collection.scrollIntoView(source?.item(at: index))
                    try? collection.updateLayout()
                    animation.configuration = DirectConnectedAnimationConfiguration()
                    Task {
                        _ = try? await collection.tryStartConnectedAnimationAsync(
                            animation, source?.item(at: index), "ConnectedElement"
                        ).get()
                    }
                }
            })
    }

    /// 上游的示例 3：SamplePage1 和 SamplePage2 之间用按钮导航，配置由单选框选。Frame 高 500、最小宽 500、最小高 300。
    private static func simple() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <Button Name="Navigate" HorizontalAlignment="Stretch" Content="Navigate"/>
                    <TextBlock Margin="0,6" Style="{ThemeResource BaseTextBlockStyle}" Text="Configurations"/>
                    <RadioButtons Name="ConfigurationPanel" SelectedIndex="0">
                        <RadioButton Content="Default" GroupName="Configuration" IsChecked="True"/>
                        <RadioButton Content="Gravity" GroupName="Configuration"/>
                        <RadioButton Content="Direct" GroupName="Configuration"/>
                        <RadioButton Content="Basic" GroupName="Configuration"/>
                    </RadioButtons>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("A simple connected animation"),
            xaml: """
                <Frame
                    Name="ContentFrame"
                    Height="500"
                    MinWidth="500"
                    MinHeight="300"/>
                """,
            swift: """
                let contentFrame = try XamlReader.load(xaml) as! Frame
                // Options: Button "Navigate", RadioButtons "Configurations" (Default, Gravity, Direct, Basic)

                // NavigateButton_Click. On the first page the forward animation starts from its source element,
                // on the second page the backward one starts from the destination element. "Default" leaves the configuration alone.
                let navigateButton_Click = {
                    let onFirstPage = ((try? contentView.findName("SourceElement")) ?? nil) != nil
                    let key = onFirstPage ? "ForwardConnectedAnimation" : "BackwardConnectedAnimation"
                    let element = (try? contentView.findName(onFirstPage ? "SourceElement" : "DestinationElement")) as! UIElement
                    let animation = try ConnectedAnimationService.getForCurrentView().prepareToAnimate(key, element)
                    let configuration = GetConfiguration()   // nil for "Default", GravityConnectedAnimationConfiguration(), ...
                    // A null Configuration is not a valid value: for "Default" the animation keeps its own.
                    if let configuration { animation.configuration = configuration }
                    try? contentFrame.navigate(pageType, Int32(onFirstPage ? 2 : 1), SuppressNavigationTransitionInfo())
                }

                // Arriving on the second page (SamplePage2.OnNavigatedTo): the content panel follows the connected element in
                let transitions = TransitionCollection()
                transitions.append(EntranceThemeTransition())
                contentPanel.transitions = transitions
                ConnectedAnimationService.getForCurrentView().getAnimation("ForwardConnectedAnimation")?.tryStart(destinationElement)

                // Arriving back on the first page (SamplePage1.OnNavigatedTo)
                ConnectedAnimationService.getForCurrentView().getAnimation("BackwardConnectedAnimation")?.tryStart(sourceElement)
                """,
            options: options,
            wire: { root in
                let frame = root as! Frame
                let navigate: Button = options.requireElement("Navigate")
                let configurationPanel: RadioButtons = options.requireElement("ConfigurationPanel")
                frame.navigated.addHandler { _, args in
                    guard let page = args?.content as? WinUI.Page, let index = boxedInt32(args?.parameter) else { return }
                    let xaml = index == 2 ? PageTransitionSample.samplePage2XAML : PageTransitionSample.samplePage1XAML
                    let view: FrameworkElement = App.context.requireXaml(withString: xaml)
                    page.content = view
                    guard let service = try? ConnectedAnimationService.getForCurrentView() else { return }
                    if index == 2 {
                        // SamplePage2.OnNavigatedTo：内容面板跟着连接元素做进入动画。
                        guard let animation = try? service.getAnimation("ForwardConnectedAnimation") else { return }
                        let contentPanel: StackPanel = view.requireElement("ContentPanel")
                        let transitions = TransitionCollection()
                        transitions.append(EntranceThemeTransition())
                        contentPanel.transitions = transitions
                        let destinationElement: Grid = view.requireElement("DestinationElement")
                        try? animation.tryStart(destinationElement)
                    } else if let animation = try? service.getAnimation("BackwardConnectedAnimation") {
                        // SamplePage1.OnNavigatedTo
                        let sourceElement: Grid = view.requireElement("SourceElement")
                        try? animation.tryStart(sourceElement)
                    }
                }
                navigate.click.addHandler { _, _ in
                    // 第一个页面上有 SourceElement：从它去第二个页面；否则反过来。
                    guard let view = (frame.content as? WinUI.Page)?.content as? FrameworkElement else { return }
                    let forward = ((try? view.findName("SourceElement")) ?? nil) != nil
                    guard let service = try? ConnectedAnimationService.getForCurrentView() else { return }
                    let element = ((try? view.findName(forward ? "SourceElement" : "DestinationElement")) ?? nil) as? UIElement
                    let key = forward ? "ForwardConnectedAnimation" : "BackwardConnectedAnimation"
                    if let animation = try? service.prepareToAnimate(key, element),
                        let configuration = configuration(at: configurationPanel.selectedIndex)
                    {
                        animation.configuration = configuration
                    }
                    try? frame.navigate(samplePageType, Int32(forward ? 2 : 1), SuppressNavigationTransitionInfo())
                }
                try? frame.navigate(samplePageType, Int32(1), SuppressNavigationTransitionInfo())
            })
    }

    /// 上游的示例 4：ItemsRepeaterCollectionPage 进出 DetailedInfoPage。ItemsRepeater 没有内置的连接动画方法，直接用服务。Frame 高 400、最小宽 500。
    private static func repeater() -> ControlExample {
        ControlExample(
            header: tr("Connected animation with ItemsRepeater"),
            xaml: """
                <StackPanel>
                    <TextBlock
                        Margin="0,0,0,12"
                        TextWrapping="WrapWholeWords"
                        Text="Unlike ListView and GridView, ItemsRepeater does not have built-in ConnectedAnimation methods. Use ConnectedAnimationService.PrepareToAnimate() directly, and manually find the target element in the visual tree. Click an item to navigate with a connected animation."/>
                    <Frame
                        Name="ContentFrame"
                        Height="400"
                        MinWidth="500"/>
                </StackPanel>
                """,
            swift: """
                // Repeater_ElementPrepared wires Tapped and KeyDown on every item; Enter or Space activates the focused item.
                let navigateToItem = { (element: FrameworkElement) in
                    storedIndex = repeater.getElementIndex(element)
                    // Unlike ListView, ItemsRepeater doesn't have PrepareConnectedAnimation().
                    // Instead, find the named element in the template and use ConnectedAnimationService directly.
                    ConnectedAnimationService.getForCurrentView().prepareToAnimate("ForwardConnectedAnimation", element.image("ConnectedElement"))
                    try? frame.navigate(pageType, storedIndex, SuppressNavigationTransitionInfo())
                }

                // Back on the repeater page (upstream OnNavigatedTo): restore the scroll position, start the back animation on the
                // image inside the stored item's element, and return keyboard focus to that element.
                scrollViewer.changeView(nil, persistedScrollPosition, nil, disableAnimation: true)
                let container = repeater.tryGetElement(storedIndex) as! FrameworkElement
                let animation = ConnectedAnimationService.getForCurrentView().getAnimation("BackConnectedAnimation")!
                animation.configuration = DirectConnectedAnimationConfiguration()
                animation.tryStart(container.image("ConnectedElement"))
                container.focus(.programmatic)
                """,
            wire: { root in
                let frame: Frame = root.requireElement("ContentFrame")
                let data = CustomDataObject.getDataObjects(includeAllItems: true)
                var storedIndex: Int32?
                var persistedScrollPosition = 0.0
                wireBackAnimationPreparation(frame)
                frame.navigated.addHandler { _, args in
                    guard let args, let page = args.content as? WinUI.Page else { return }
                    if let index = boxedInt32(args.parameter), index >= 0 {
                        showDetailPage(page, item: data[Int(index)])
                        return
                    }

                    // ItemsRepeaterCollectionPage
                    let view: ScrollViewer = App.context.requireXaml(withString: repeaterXAML)
                    page.content = view
                    let repeater: ItemsRepeater = view.requireElement("Repeater")
                    repeater.itemsSource = items(data)
                    repeater.prepareElements { item, element in
                        guard let item = item as? CustomDataObject else { return }
                        element.image("ConnectedElement").source = sampleImage(item.imageLocation)
                        element.textBlock("Title").text = item.title
                        try? AutomationProperties.setName(element, item.title)
                        // 上游 NavigateToItem：ItemsRepeater 没有 PrepareConnectedAnimation，直接对模板里的图片用服务。
                        let navigateToItem = { (element: FrameworkElement) in
                            guard let repeater = ancestor(ItemsRepeater.self, of: element),
                                let frame = ancestor(Frame.self, of: element),
                                let index = try? repeater.getElementIndex(element)
                            else { return }
                            _ = try? ConnectedAnimationService.getForCurrentView().prepareToAnimate(
                                "ForwardConnectedAnimation", element.image("ConnectedElement"))
                            storedIndex = index
                            persistedScrollPosition = ancestor(ScrollViewer.self, of: element)?.verticalOffset ?? 0
                            try? frame.navigate(samplePageType, index, SuppressNavigationTransitionInfo())
                        }
                        // Tab 把焦点移进这一组一次；方向键在条目间移动，回车和空格激活焦点所在的条目。
                        let activate = { (sender: Any?) in
                            guard let element = sender as? FrameworkElement else { return }
                            navigateToItem(element)
                        }
                        element.tapped.addHandler { sender, _ in activate(sender) }
                        element.keyDown.addHandler { sender, args in
                            guard args?.key == .enter || args?.key == .space else { return }
                            args?.handled = true
                            activate(sender)
                        }
                    }

                    // 回来时（上游 OnNavigatedTo）：恢复滚动位置，从条目里的图片播放返回动画，焦点回到这个条目。
                    guard args.navigationMode == .back, let index = storedIndex else { return }
                    try? view.changeView(nil, persistedScrollPosition, nil, true)
                    try? view.updateLayout()
                    let container = (try? repeater.tryGetElement(index)) as? FrameworkElement
                    if let animation = try? ConnectedAnimationService.getForCurrentView().getAnimation("BackConnectedAnimation") {
                        animation.configuration = DirectConnectedAnimationConfiguration()
                        if let target = container.flatMap({ try? $0.findName("ConnectedElement") as? UIElement }) {
                            try? animation.tryStart(target)
                        }
                    }
                    try? container?.focus(.programmatic)
                }
                try? frame.navigate(samplePageType, Int32(-1), SuppressNavigationTransitionInfo())
            })
    }

    /// 上游的 DetailedInfoPage：图片是连接动画的终点，旁边的面板是协调元素，跟着一起移动。
    private static func showDetailPage(_ page: WinUI.Page, item: CustomDataObject) {
        let view: Grid = App.context.requireXaml(withString: detailXAML)
        page.content = view
        let image: Image = view.requireElement("DetailedImage")
        image.source = sampleImage(item.imageLocation)
        view.textBlock("Title").text = item.title
        view.textBlock("Views").text = item.views
        view.textBlock("Likes").text = item.likes
        view.textBlock("Description").text = item.description
        let goBackButton: Button = view.requireElement("GoBackButton")
        goBackButton.click.addHandler { sender, _ in
            try? ancestor(Frame.self, of: sender as! Button)?.goBack()
        }
        // 上游 GoBackButton_Loaded：落在详情页时焦点在返回按钮上，并把它滚进视口。
        goBackButton.loaded.addHandler { sender, _ in
            try? (sender as? Button)?.focus(.programmatic)
            try? (sender as? FrameworkElement)?.startBringIntoView()
        }
        // 上游 OnNavigatedTo：连接动画加协调元素。
        let animation = try? ConnectedAnimationService.getForCurrentView().getAnimation("ForwardConnectedAnimation")
        try? animation?.tryStart(image, ElementList([(try? view.findName("CoordinatedPanel")) as? UIElement]))
    }

    /// 上游 DetailedInfoPage.OnNavigatingFrom：离开详情页时，从它的大图准备返回动画。处理器挂在 Frame 上，只从 sender 找当前页。
    private static func wireBackAnimationPreparation(_ frame: Frame) {
        frame.navigating.addHandler { sender, _ in
            guard let page = (sender as? Frame)?.content as? WinUI.Page,
                let view = page.content as? FrameworkElement,
                let image = try? view.findName("DetailedImage") as? Image
            else { return }
            try? ConnectedAnimationService.getForCurrentView().prepareToAnimate("BackConnectedAnimation", image)
        }
    }

    /// 上游 GetConfiguration："Default" 是 nil，用默认配置。
    private static func configuration(at index: Int32) -> ConnectedAnimationConfiguration? {
        switch index {
        case 1: GravityConnectedAnimationConfiguration()
        case 2: DirectConnectedAnimationConfiguration()
        case 3: BasicConnectedAnimationConfiguration()
        default: nil
        }
    }

    // 上游 SamplePages/CollectionPage.xaml。模板里图片叫 Image：它是连接元素，prepareConnectedAnimation 按名字找它。
    private static let collectionXAML = """
        <ListView
            xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
            Name="Collection"
            IsItemClickEnabled="True"
            SelectionMode="None">
            <ListView.ItemTemplate>
                <DataTemplate>
                    <Grid Name="Entry" Margin="0,12,0,12">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="Auto" MinWidth="150"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>

                        <!-- The image to connect between pages -->
                        <Image Name="Image" MaxHeight="100" Stretch="Fill"/>

                        <StackPanel Grid.Column="1" Margin="12,0,0,0">
                            <TextBlock
                                Name="Title"
                                Margin="0,0,0,6"
                                HorizontalAlignment="Left"
                                Style="{ThemeResource SubtitleTextBlockStyle}"/>
                            <StackPanel Orientation="Horizontal">
                                <TextBlock FontWeight="Bold" Style="{ThemeResource CaptionTextBlockStyle}" Text="Views: "/>
                                <TextBlock Name="Views" Margin="5,0,0,0" Style="{ThemeResource CaptionTextBlockStyle}"/>
                                <TextBlock Margin="8,0,0,0" FontWeight="Bold" Style="{ThemeResource CaptionTextBlockStyle}" Text="Likes: "/>
                                <TextBlock Name="Likes" Margin="5,0,0,0" Style="{ThemeResource CaptionTextBlockStyle}"/>
                            </StackPanel>
                            <StackPanel Orientation="Horizontal">
                                <TextBlock
                                    Name="Description"
                                    MaxWidth="500"
                                    MaxHeight="40"
                                    Margin="0,8,0,0"
                                    FontStyle="Italic"
                                    Style="{ThemeResource BodyTextBlockStyle}"
                                    TextTrimming="CharacterEllipsis"
                                    TextWrapping="Wrap"/>
                            </StackPanel>
                        </StackPanel>
                    </Grid>
                </DataTemplate>
            </ListView.ItemTemplate>
        </ListView>
        """

    // 上游 SamplePages/DetailedInfoPage.xaml。
    private static let detailXAML = """
        <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" RowDefinitions="Auto,*">
            <Grid>
                <Button
                    Name="GoBackButton"
                    HorizontalAlignment="Left"
                    VerticalAlignment="Top"
                    Content="Go Back"/>
            </Grid>

            <Grid Name="HeaderContent" Margin="20,52,20,20" ColumnDefinitions="Auto,*">
                <!-- Connected image -->
                <Image
                    Name="DetailedImage"
                    MaxHeight="400"
                    VerticalAlignment="Top"
                    Stretch="Uniform"/>

                <!-- Panel to be coordinated with connected animation -->
                <StackPanel
                    Name="CoordinatedPanel"
                    Grid.Column="1"
                    Margin="20,0"
                    VerticalAlignment="Top">
                    <TextBlock Name="Title" Margin="0,0,0,10" Style="{ThemeResource SubheaderTextBlockStyle}"/>
                    <StackPanel Orientation="Horizontal">
                        <TextBlock FontWeight="Bold" Style="{ThemeResource SubtitleTextBlockStyle}" Text="Views: "/>
                        <TextBlock Name="Views" Margin="5,0,0,0" Style="{ThemeResource SubtitleTextBlockStyle}"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal">
                        <TextBlock FontWeight="Bold" Style="{ThemeResource SubtitleTextBlockStyle}" Text="Likes: "/>
                        <TextBlock Name="Likes" Margin="5,0,0,0" Style="{ThemeResource SubtitleTextBlockStyle}"/>
                    </StackPanel>
                </StackPanel>
            </Grid>

            <!-- Panel containing more info, to be shown after the connected animation -->
            <Grid Grid.Row="1" Margin="10">
                <TextBlock Name="Description" Style="{ThemeResource SubtitleTextBlockStyle}"/>
            </Grid>
        </Grid>
        """

    // 上游 SamplePages/CardPage.xaml。上游的 ItemContainerStyle 是示例应用自己的 GridViewItemRevealStyle（外边距 4），这里没有。
    private static let cardPageXAML = """
        <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <GridView
                Name="Collection"
                MaxWidth="1400"
                HorizontalAlignment="Center"
                IsItemClickEnabled="True">
                <GridView.ItemTemplate>
                    <DataTemplate>
                        <!-- The card is the element to connect between the grid and the detail panel -->
                        <Grid Name="ConnectedElement" Width="150" Height="110" CornerRadius="4">
                            <Image Name="Image" Stretch="UniformToFill"/>
                            <Border
                                Padding="8,4"
                                VerticalAlignment="Bottom"
                                Background="{ThemeResource AcrylicBackgroundFillColorBaseBrush}">
                                <TextBlock Name="Title" Style="{ThemeResource CaptionTextBlockStyle}"/>
                            </Border>
                        </Grid>
                    </DataTemplate>
                </GridView.ItemTemplate>
            </GridView>

            <Grid
                Name="SmokeGrid"
                HorizontalAlignment="Stretch"
                VerticalAlignment="Stretch"
                Background="{ThemeResource SmokeFillColorDefaultBrush}"
                Visibility="Collapsed">
                <Grid
                    Name="DestinationElement"
                    Width="400"
                    Height="320"
                    HorizontalAlignment="Center"
                    VerticalAlignment="Center"
                    BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                    BorderThickness="1"
                    CornerRadius="8"
                    RowDefinitions="*,Auto">
                    <Image Name="DetailImage" Stretch="UniformToFill"/>
                    <Button
                        Name="CloseButton"
                        Width="36"
                        Height="36"
                        Margin="8"
                        HorizontalAlignment="Right"
                        VerticalAlignment="Top"
                        AutomationProperties.Name="Close"
                        ToolTipService.ToolTip="Close">
                        <FontIcon FontSize="14" Glyph="&#xE711;"/>
                    </Button>
                    <StackPanel
                        Grid.Row="1"
                        Padding="16,12"
                        Background="{ThemeResource CardBackgroundFillColorDefaultBrush}">
                        <TextBlock Name="DetailTitle" Style="{ThemeResource SubtitleTextBlockStyle}"/>
                        <TextBlock
                            Name="DetailDescription"
                            Margin="0,4,0,0"
                            Foreground="{ThemeResource TextFillColorSecondaryBrush}"
                            MaxLines="3"
                            Style="{ThemeResource BodyTextBlockStyle}"
                            TextWrapping="Wrap"/>
                    </StackPanel>
                </Grid>
            </Grid>
        </Grid>
        """

    // 上游 SamplePages/ItemsRepeaterCollectionPage.xaml。
    private static let repeaterXAML = """
        <ScrollViewer
            xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
            Name="ScrollViewer"
            TabFocusNavigation="Once">
            <ItemsRepeater Name="Repeater" XYFocusKeyboardNavigation="Enabled">
                <ItemsRepeater.Layout>
                    <UniformGridLayout
                        MinColumnSpacing="8"
                        MinItemHeight="120"
                        MinItemWidth="150"
                        MinRowSpacing="8"/>
                </ItemsRepeater.Layout>
                <ItemsRepeater.ItemTemplate>
                    <DataTemplate>
                        <!-- ItemsRepeater has no focus or selection of its own: the item's Grid is a tab stop, and Enter, Space
                             or a tap activate it (handled in code). -->
                        <Grid
                            Name="Item"
                            CornerRadius="4"
                            IsTabStop="True"
                            UseSystemFocusVisuals="True">
                            <Image Name="ConnectedElement" Stretch="UniformToFill"/>
                            <Border
                                VerticalAlignment="Bottom"
                                Background="{ThemeResource AcrylicBackgroundFillColorBaseBrush}"
                                Padding="8,4">
                                <TextBlock
                                    Name="Title"
                                    Style="{ThemeResource CaptionTextBlockStyle}"
                                    Foreground="{ThemeResource TextFillColorPrimaryBrush}"/>
                            </Border>
                        </Grid>
                    </DataTemplate>
                </ItemsRepeater.ItemTemplate>
            </ItemsRepeater>
        </ScrollViewer>
        """
}
