# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

MenubarManager — a macOS menu bar manager (hide/show/rearrange menu bar items, customize menu bar appearance, hotkeys, search). Swift 5 / SwiftUI + AppKit, macOS 14.0+ deployment target (it relies on macOS 14 system APIs; don't add backwards-compat for older versions). Licensed GPL-3.0. Bundle ID `com.rabelais88.menubarmanager`.

This is a fork of upstream Ice (jordanbaird/Ice), renamed to MenubarManager. The Xcode project, target, scheme and source folder are named `MenubarManager`; only standalone "Ice" was renamed, so internal types such as `IceBar`, `IceForm` and `IceSection` keep their original names.

## Commands

- Build/run: open `MenubarManager.xcodeproj` in Xcode (scheme `MenubarManager`), or `xcodebuild -project MenubarManager.xcodeproj -scheme MenubarManager build`.
- Lint: `swiftlint --strict` (the CI check in `.github/workflows/lint.yml` runs with `--strict`; config in `.swiftlint.yml`). Warnings fail CI.
- There is no test target.
- Running the app requires Accessibility and Screen Recording permissions (see `MenubarManager/Permissions/`).

## Architecture

- **`AppState`** (`MenubarManager/Main/AppState.swift`) is the root `@MainActor` model. It lazily owns every manager (appearance, events, menu bar items, menu bar, permissions, settings, updates, notifications, image cache, spacing) and each manager holds a reference back to `appState`. Dependency wiring goes through it.
- **`MenubarManager/MenuBar/`** — core domain. `MenuBarManager` owns `MenuBarSection`s (visible / hidden / always-hidden), each driven by a `ControlItem` (the status item whose length is toggled to push items off-screen). `MenuBarItemManager` discovers and moves third-party items; `MenuBarItemImageCache` captures their images. `Appearance/` renders the tint/shadow/border/shape overlay panels. `Spacing/` and `Search/` are separate features.
- **`MenubarManager/Bridging/`** — wrappers over private CoreGraphics/SkyLight (CGS) APIs (`Private.swift`) and deprecated APIs (`Deprecated.swift`). Window enumeration and item moving depend on these; changes here are fragile across macOS versions.
- **`MenubarManager/Events/`, `MenubarManager/Hotkeys/`** — global/local event monitors and event taps (hover, click, scroll to show items), plus hotkey registration.
- **`MenubarManager/Settings/`** — `SettingsManagers/` persist settings (UserDefaults via `Utilities/Defaults.swift`); `SettingsPanes/` are the SwiftUI panes. Config schema changes are versioned (e.g. `MenuBarAppearanceConfigurationV1/V2`) and migrated via `Utilities/MigrationManager.swift`.
- **`MenubarManager/UI/`** — reusable SwiftUI/AppKit components (`IceUI` form controls, `IceBar` secondary bar for hidden items, `LayoutBar` drag-and-drop arranging, pickers, view modifiers).
- **`MenubarManager/Updates/`** — Sparkle-based updates (SwiftPM dependencies are pinned in `MenubarManager.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`).
