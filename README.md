# Swift WinUI Gallery

An open-source Swift implementation of [Microsoft's WinUI Gallery](https://github.com/microsoft/WinUI-Gallery): the same
controls, samples and documentation, written in Swift on WinUI 3 / Windows App SDK. Its purpose is to show what Swift
can do as a platform for native Windows apps and to serve as a reference for developers building WinUI apps in Swift.
It is available on the [Microsoft Store](https://apps.microsoft.com/detail/9P04FDLC8D0V).

<a href="https://apps.microsoft.com/detail/9P04FDLC8D0V"><picture><source media="(prefers-color-scheme: dark)" srcset="https://get.microsoft.com/images/en-us%20light.svg"><img alt="Get it from Microsoft Store" src="https://get.microsoft.com/images/en-us%20dark.svg" width="200"></picture></a>

> **Status: complete.** Every page of the original gallery is ported except the six experimental ones, which wait for a
> stable Windows App SDK. Individual samples that differ from upstream are marked with a TODO in the source.

## Screenshots

| Light theme | Dark theme |
| :--: | :--: |
| ![Home page](docs/images/home-light.png) | ![All controls page](docs/images/all-controls-dark.png) |
| ![Button page with the Swift source of a sample open](docs/images/button-source-light.png) | !["Using XAML from Swift" page](docs/images/xaml-in-swift-dark.png) |

![Opening the Basic input group in the navigation pane, then the Button page, then the Swift source of its first sample](docs/images/navigation.gif)

## Why RsUI

[swift-winui](https://github.com/rayman-zhao/swift-winui), one of the
[swift-winrt](https://github.com/rayman-zhao/swift-winrt) projections, exposes the WinUI 3 API to Swift and stops
there: it provides the controls, not an application. The app class, main window, navigation, tabs, title bar,
settings, theming, multiple windows and localization all have to be written on top of it, and Microsoft's gallery
carries that whole shell next to its control pages. Starting straight from `swift-winui` would have meant porting
the shell before the first control page.

[RsUI](https://github.com/rayman-zhao/RsUI) is that shell, already built on the projections and shared with other
Swift WinUI apps: a tabbed, multi-window window with a navigation pane and title bar, URL-based navigation, a
settings page with theme and language, single-instance activation, and localization through the app's string
catalogs. On top of it the gallery consists of nothing but its content. Work on the framework side goes into RsUI
and the projections, where every app built on them benefits, instead of into a shell only this gallery could use.

## Build and run

- Windows 10 or 11
- Visual Studio 2022 or later with the *Desktop development with C++* workload, which provides the MSVC toolchain
  and Windows SDK that Swift needs
- [Swift for Windows](https://www.swift.org/install/windows/) 6.4 or later, the `swift-tools-version` in `Package.swift`
- The Windows App SDK 2.5.1 runtime, which the app loads at start-up
  ([runtime downloads](https://learn.microsoft.com/windows/apps/windows-app-sdk/downloads))

```text
swift build
swift run
```

## License and trademarks

Released under the [MIT License](LICENSE); built on RsUI, also MIT-licensed. This is an independent community
project, not affiliated with, endorsed or sponsored by Microsoft. *WinUI* and *Windows* are trademarks of Microsoft
Corporation, *Swift* and the Swift logo are trademarks of Apple Inc.; they are used here only to name the
technologies this project builds on. The app icon combines the WinUI Gallery icon, Copyright (c) Microsoft
Corporation and released under the MIT License, with the Swift logo. The control tile images, the home page
artwork, the sample images and videos, the design illustrations and the icon data are also taken from WinUI
Gallery. The privacy policy is in [docs/privacy-policy.md](docs/privacy-policy.md), and the components the app
is built on, with their licenses, are listed in [docs/third-party-notices.md](docs/third-party-notices.md).
