# Changelog

## v0.2.0 - 2026-04-16

Summary:
- Replaced the anchored menu bar popup with a real centered main window
- Main window now opens in the middle of the screen and can be dragged/resized normally
- Added a Launch at Login toggle inside the app
- Added regression tests for centered-window sizing and launch-at-login state management

Details:
- Clicking the menu bar icon now opens a standalone NSWindow instead of a MenuBarExtra attached window
- The window frame is clamped to the visible screen and centered on open
- Launch at Login is backed by ServiceManagement and exposed as a simple toggle in the composer area

## v0.1.0 - 2026-04-16

Initial release.
- macOS menu bar stash app
- Store temporary text, links, and images
- Menu bar count for unresolved items
- Local persistence and simple detail editing
