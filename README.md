# StashBar

StashBar is a macOS-only menu bar app for temporarily parking thoughts, links, and images until you finish processing them.

## Highlights

- Menu bar count for unresolved stash items
- Lightweight SwiftUI interface
- Store text, links, and images in one item
- Mark items done when processed
- Browse active and completed items in a simple split view
- Local-first persistence in Application Support

## Development

Requirements:

- macOS
- Xcode 16+
- XcodeGen (`brew install xcodegen`)

Generate the project:

```bash
xcodegen generate
```

Build:

```bash
xcodebuild -project StashBar.xcodeproj -scheme StashBar -configuration Debug build
```

Run tests:

```bash
xcodebuild test -project StashBar.xcodeproj -scheme StashBar -destination 'platform=macOS'
```

## Release

Pushing a tag like `v0.1.0` triggers the GitHub Actions release workflow. It builds the macOS app, packages both `.zip` and `.dmg`, generates release notes automatically, and uploads the assets to the GitHub Release.
