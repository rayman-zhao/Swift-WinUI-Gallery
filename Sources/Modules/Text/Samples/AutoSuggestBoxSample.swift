import ControlsModule
import Foundation
import RsUI
import WinUI

/// AutoSuggestBox 的示例，对应上游 Samples/AutoSuggestBox/AutoSuggestBoxPage.xaml。
/// 输出文字上游套 OutputTextBlockStyle（正文样式加 8,8,0,0 的边距），这个样式是上游应用自己的，这里直接写边距。
/// XAML 不读 Swift 对象的属性，建议列表显示不出条目的标题：示例 2 的条目是标题字符串，选中的条目按标题查回。
enum AutoSuggestBoxSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            basic(),
            searchBox(),
        ]
    }

    private static func basic() -> ControlExample {
        ControlExample(
            header: tr("A basic autosuggest box."),
            xaml: """
                <StackPanel Orientation="Horizontal">
                    <AutoSuggestBox Name="Control1" Width="300" AutomationProperties.Name="Basic AutoSuggestBox"/>
                    <TextBlock Name="SuggestionOutput" Margin="8,8,0,0" FontFamily="Global User Interface"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let suggestBox = try root.findName("Control1") as! AutoSuggestBox
                let suggestionOutput = try root.findName("SuggestionOutput") as! TextBlock

                suggestBox.textChanged.addHandler { sender, args in
                    // Since selecting an item will also change the text,
                    // only listen to changes caused by user entering text.
                    guard args?.reason == .userInput else { return }
                    // cats: the list of cat breeds, see the sample source
                    let keys = sender?.text.lowercased().split(separator: " ") ?? []
                    var suitableItems = cats.filter { cat in keys.allSatisfy { cat.lowercased().contains($0) } }
                    if suitableItems.isEmpty {
                        suitableItems.append("No results found")
                    }
                    sender?.itemsSource = items(suitableItems)
                }
                suggestBox.suggestionChosen.addHandler { _, args in
                    suggestionOutput.text = boxedString(args?.selectedItem) ?? ""
                }
                """,
            wire: { root in
                let suggestBox = try root.findName("Control1") as! AutoSuggestBox
                let suggestionOutput = try root.findName("SuggestionOutput") as! TextBlock

                suggestBox.textChanged.addHandler { sender, args in
                    // Since selecting an item will also change the text,
                    // only listen to changes caused by user entering text.
                    guard args?.reason == .userInput else { return }
                    // cats: the list of cat breeds, see the sample source
                    let keys = sender?.text.lowercased().split(separator: " ") ?? []
                    var suitableItems = cats.filter { cat in keys.allSatisfy { cat.lowercased().contains($0) } }
                    if suitableItems.isEmpty {
                        suitableItems.append("No results found")
                    }
                    sender?.itemsSource = items(suitableItems)
                }
                suggestBox.suggestionChosen.addHandler { _, args in
                    suggestionOutput.text = boxedString(args?.selectedItem) ?? ""
                }
            })
    }

    private static func searchBox() -> ControlExample {
        ControlExample(
            header: tr("An AutoSuggestBox that provides a SearchBox experience"),
            xaml: """
                <Grid RowDefinitions="Auto,Auto">
                    <AutoSuggestBox Name="Control2" Width="300" HorizontalAlignment="Left" PlaceholderText="Type a control name"
                                    QueryIcon="Find"/>
                    <RelativePanel Name="ControlDetails" Grid.Row="1" Margin="0,8,0,0" HorizontalAlignment="Left" Visibility="Collapsed">
                        <Image Name="ControlImage" Height="75"/>
                        <TextBlock Name="ControlTitle" Margin="8,0,0,0" RelativePanel.RightOf="ControlImage" Style="{StaticResource BaseTextBlockStyle}"/>
                        <TextBlock Name="ControlSubtitle" Margin="8,0,0,0" RelativePanel.AlignLeftWith="ControlTitle"
                                   RelativePanel.Below="ControlTitle" TextWrapping="WrapWholeWords"/>
                    </RelativePanel>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let suggestBox = try root.findName("Control2") as! AutoSuggestBox
                let controlDetails = try root.findName("ControlDetails") as! RelativePanel
                let controlImage = try root.findName("ControlImage") as! Image
                let controlTitle = try root.findName("ControlTitle") as! TextBlock
                let controlSubtitle = try root.findName("ControlSubtitle") as! TextBlock
                var suggestions: [ControlItem] = []

                // searchControls and chosenControl are at the end of the sample source
                let showControl = { (control: ControlItem) in
                    controlDetails.visibility = .visible
                    // Upstream: new BitmapImage(new Uri(control.ImagePath))
                    controlImage.source = sampleImage(control.image, type: "png")
                    controlTitle.text = control.localizedTitle
                    controlSubtitle.text = control.localizedSubtitle
                }
                //We only want to get results when it was a user typing,
                //otherwise we assume the value got filled in by TextMemberPath
                //or the handler for SuggestionChosen
                suggestBox.textChanged.addHandler { sender, args in
                    guard args?.reason == .userInput else { return }
                    suggestions = searchControls(sender?.text ?? "")
                    // XAML cannot read a property of a Swift object, so the list shows the controls' titles
                    let titles = suggestions.map(\\.localizedTitle)
                    sender?.itemsSource = items(titles.isEmpty ? ["No results found"] : titles)
                }
                //Don't autocomplete the TextBox when we are showing "no results"
                suggestBox.suggestionChosen.addHandler { sender, args in
                    if let control = chosenControl(boxedString(args?.selectedItem), in: suggestions) {
                        sender?.text = control.localizedTitle
                    }
                }
                suggestBox.querySubmitted.addHandler { sender, args in
                    if let control = chosenControl(boxedString(args?.chosenSuggestion), in: suggestions) {
                        showControl(control)
                    } else if let text = sender?.text, !text.isEmpty {
                        if let first = searchControls(text).first {
                            showControl(first)
                        }
                    }
                }
                """,
            wire: { root in
                let suggestBox = try root.findName("Control2") as! AutoSuggestBox
                let controlDetails = try root.findName("ControlDetails") as! RelativePanel
                let controlImage = try root.findName("ControlImage") as! Image
                let controlTitle = try root.findName("ControlTitle") as! TextBlock
                let controlSubtitle = try root.findName("ControlSubtitle") as! TextBlock
                var suggestions: [ControlItem] = []

                // searchControls and chosenControl are at the end of the sample source
                let showControl = { (control: ControlItem) in
                    controlDetails.visibility = .visible
                    // Upstream: new BitmapImage(new Uri(control.ImagePath))
                    controlImage.source = sampleImage(control.image, type: "png")
                    controlTitle.text = control.localizedTitle
                    controlSubtitle.text = control.localizedSubtitle
                }
                //We only want to get results when it was a user typing,
                //otherwise we assume the value got filled in by TextMemberPath
                //or the handler for SuggestionChosen
                suggestBox.textChanged.addHandler { sender, args in
                    guard args?.reason == .userInput else { return }
                    suggestions = searchControls(sender?.text ?? "")
                    // XAML cannot read a property of a Swift object, so the list shows the controls' titles
                    let titles = suggestions.map(\.localizedTitle)
                    sender?.itemsSource = items(titles.isEmpty ? ["No results found"] : titles)
                }
                //Don't autocomplete the TextBox when we are showing "no results"
                suggestBox.suggestionChosen.addHandler { sender, args in
                    if let control = chosenControl(boxedString(args?.selectedItem), in: suggestions) {
                        sender?.text = control.localizedTitle
                    }
                }
                suggestBox.querySubmitted.addHandler { sender, args in
                    if let control = chosenControl(boxedString(args?.chosenSuggestion), in: suggestions) {
                        showControl(control)
                    } else if let text = sender?.text, !text.isEmpty {
                        if let first = searchControls(text).first {
                            showControl(first)
                        }
                    }
                }
            })
    }

    /// 上游的 SearchControls：标题含全部空格分隔的关键词的条目，标题以整段查询开头的排在前面。
    private static func searchControls(_ query: String) -> [ControlItem] {
        let tokens = query.split(separator: " ")
        let starts = { (item: ControlItem) in
            item.localizedTitle.range(of: query, options: .caseInsensitive)?.lowerBound == item.localizedTitle.startIndex
        }
        return ControlRegistry.shared.allItems
            .filter { item in tokens.allSatisfy { item.localizedTitle.range(of: $0, options: .caseInsensitive) != nil } }
            .sorted { starts($0) != starts($1) ? starts($0) : $0.localizedTitle < $1.localizedTitle }
    }

    private static func chosenControl(_ title: String?, in suggestions: [ControlItem]) -> ControlItem? {
        suggestions.first { $0.localizedTitle == title }
    }

    private static let cats = [
        "Abyssinian", "Aegean", "American Bobtail", "American Curl", "American Ringtail", "American Shorthair",
        "American Wirehair", "Aphrodite Giant", "Arabian Mau", "Asian cat", "Asian Semi-longhair", "Australian Mist",
        "Balinese", "Bambino", "Bengal", "Birman", "Brazilian Shorthair", "British Longhair", "British Shorthair",
        "Burmese", "Burmilla", "California Spangled", "Chantilly-Tiffany", "Chartreux", "Chausie",
        "Colorpoint Shorthair", "Cornish Rex", "Cymric", "Cyprus", "Devon Rex", "Donskoy", "Dragon Li", "Dwelf",
        "Egyptian Mau", "European Shorthair", "Exotic Shorthair", "Foldex", "German Rex", "Havana Brown", "Highlander",
        "Himalayan", "Japanese Bobtail", "Javanese", "Kanaani", "Khao Manee", "Kinkalow", "Korat", "Korean Bobtail",
        "Korn Ja", "Kurilian Bobtail", "Lambkin", "LaPerm", "Lykoi", "Maine Coon", "Manx", "Mekong Bobtail", "Minskin",
        "Napoleon", "Munchkin", "Nebelung", "Norwegian Forest Cat", "Ocicat", "Ojos Azules", "Oregon Rex",
        "Persian (modern)", "Persian (traditional)", "Peterbald", "Pixie-bob", "Ragamuffin", "Ragdoll", "Raas",
        "Russian Blue", "Russian White", "Sam Sawet", "Savannah", "Scottish Fold", "Selkirk Rex", "Serengeti",
        "Serrade Petit", "Siamese", "Siberian or\u{00B4}Siberian Forest Cat", "Singapura", "Snowshoe", "Sokoke", "Somali",
        "Sphynx", "Suphalak", "Thai", "Thai Lilac", "Tonkinese", "Toyger", "Turkish Angora", "Turkish Van",
        "Turkish Vankedisi", "Ukrainian Levkoy", "Wila Krungthep", "York Chocolate",
    ]
}
