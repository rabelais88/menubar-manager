<div align="center">
    <img src="MenubarManager/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width=200 height=200>
    <h1>MenubarManager</h1>
</div>

MenubarManager is a powerful menu bar management tool. While its primary function is hiding and showing menu bar items, it aims to cover a wide variety of additional features to make it one of the most versatile menu bar tools available.

> [!IMPORTANT]
> MenubarManager is a fork of [Ice](https://github.com/jordanbaird/Ice) by [Jordan Baird](https://github.com/jordanbaird). Most of the code and features come from the original project. See [Before Distributing This Fork](#before-distributing-this-fork) for the differences in build and signing settings.

> [!NOTE]
> MenubarManager is currently in active development. Some features have not yet been implemented. Download the latest release [here](https://github.com/jordanbaird/Ice/releases/latest) and see the roadmap below for upcoming features.

<a href="https://www.buymeacoffee.com/jordanbaird" target="_blank">
    <img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" style="height: 60px !important;width: 217px !important;">
</a>

## Install

### Manual Installation

Download the "MenubarManager.zip" file from the [latest release](https://github.com/jordanbaird/Ice/releases/latest) and move the unzipped app into your `Applications` folder.

### Homebrew

Install MenubarManager using the following command:

```sh
brew install --cask jordanbaird-ice
```

## Features/Roadmap

### Menu bar item management

- [x] Hide menu bar items
- [x] "Always-hidden" menu bar section
- [x] Show hidden menu bar items when hovering over the menu bar
- [x] Show hidden menu bar items when an empty area in the menu bar is clicked
- [x] Show hidden menu bar items by scrolling or swiping in the menu bar
- [x] Automatically rehide menu bar items
- [x] Hide application menus when they overlap with shown menu bar items
- [x] Drag and drop interface to arrange individual menu bar items
- [x] Display hidden menu bar items in a separate bar (e.g. for MacBooks with the notch)
- [x] Search menu bar items
- [x] Menu bar item spacing (BETA)
- [ ] Profiles for menu bar layout
- [ ] Individual spacer items
- [ ] Menu bar item groups
- [ ] Show menu bar items when trigger conditions are met

### Menu bar appearance

- [x] Menu bar tint (solid and gradient)
- [x] Menu bar shadow
- [x] Menu bar border
- [x] Custom menu bar shapes (rounded and/or split)
- [ ] Remove background behind menu bar
- [ ] Rounded screen corners
- [ ] Different settings for light/dark mode

### Hotkeys

- [x] Toggle individual menu bar sections
- [x] Show the search panel
- [x] Enable/disable the MenubarManager Bar
- [x] Show/hide section divider icons
- [x] Toggle application menus
- [ ] Enable/disable auto rehide
- [ ] Temporarily show individual menu bar items

### Other

- [x] Launch at login
- [x] Automatic updates
- [ ] Menu bar widgets

## Why does MenubarManager only support macOS 14 and later?

MenubarManager uses a number of system APIs that are available starting in macOS 14. As such, there are no plans to support earlier versions of macOS.

## Before Distributing This Fork

This repository is a fork of [Ice](https://github.com/jordanbaird/Ice). Some settings still point to the original author's accounts and must be changed before distributing your own builds.

### Code signing

- The target's bundle identifier is `com.rabelais88.menubarmanager` and its `DEVELOPMENT_TEAM` is set to this fork's team. To build with a different Apple developer account, select your own team in the MenubarManager target's **Signing & Capabilities** tab and change the bundle identifier.
- The project-level `DEVELOPMENT_TEAM` in `MenubarManager.xcodeproj/project.pbxproj` still holds the original author's team ID (`K2ATHQPJDP`). The target-level setting overrides it, so builds are not affected, but you may want to clear it.
- Accessibility and Screen Recording permissions are tied to the app's signing identity and bundle ID. After changing either, grant the permissions again in System Settings. If the original Ice is installed, quit or remove it to avoid confusion.

### Automatic updates (Sparkle)

`MenubarManager/Info.plist` contains the original author's update settings:

- `SUFeedURL`: the original appcast URL (`https://jordanbaird.github.io/ice-releases/appcast.xml`)
- `SUPublicEDKey`: the original author's public signing key

If left unchanged, a build with automatic updates enabled may be replaced by the original Ice releases. Choose one of the following:

| Goal | Action |
| --- | --- |
| Local testing only | Leave `Info.plist` as is and turn off automatic update checks in settings. Debug builds already block manual update checks (`#if DEBUG` in `UpdatesManager.swift`). |
| Remove updates entirely | Set `startingUpdater: false` in `UpdatesManager`, remove both keys from `Info.plist`, and hide the update UI in settings. Removing the keys alone is not enough: Sparkle starts at launch and shows an error dialog when they are missing. |
| Distribute your own builds | Host your own appcast, set its URL as `SUFeedURL`, generate a key pair with Sparkle's `generate_keys`, and set the public key as `SUPublicEDKey`. |

## License

MenubarManager is available under the [GPL-3.0 license](LICENSE).

This project is a fork of [Ice](https://github.com/jordanbaird/Ice), Copyright (C) 2024 Jordan Baird, which is also licensed under GPL-3.0.
