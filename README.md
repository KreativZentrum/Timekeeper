# Timekeeper 0.2

A local-first solo time tracker for desktop browsers, with development targets for Mac and iPhone. Start with the [illustrated user manual](USER-MANUAL.md).

Open App/Timekeeper.html in desktop Chrome. Back up older copies first. The app works offline. Optional manual sync uses a selected shared JSON file with a local comparison snapshot, revision checks and a three-way merge. Use one device at a time. A local write cannot guarantee cloud propagation. Keep personal records outside this repository.

## Apple development

The SwiftUI apps display the bundled interface through WKWebView. The menu and widget share their respective local ledger with the app. External files use coordinated reads and writes through the full app. Neither the widget nor the menu syncs independently.

Open Package.swift with Xcode 15 or later on macOS 14 or later, or use swift run Timekeeper. For all targets run xcodegen generate then open Timekeeper.xcodeproj. Desktop targets macOS 14 and Timekeeper targets iOS 17 with the QuickTimer extension. Configure a signing team, unique bundle IDs and matching provisioned App Group in project.yml and Shared/Ledger.swift. No credentials or signing materials are included.

## Tests and validation

With Playwright installed, run CHROME=/path/to/chromium node Tests/check.cjs and CHROME=/path/to/chromium node Tests/sync.cjs. The latter uses isolated profiles and simulated file handles. The tests do not exercise provider replication or Apple APIs.

Before release, build and sign the Apple targets, check launch, widget changes and permission revocation. Verify file creation, read, write and reopen with each provider. Test both offline divergence and handoff of a running timer on real devices. No background sync, automatic conflict resolution for incompatible edits, invoicing or rate history is included.
