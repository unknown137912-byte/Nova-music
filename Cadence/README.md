# Cadence

Cadence is the native macOS SwiftUI successor being built from NOVA Music's active product surface.

## Current implementation status

This initial foundation provides a native SwiftUI application shell, a reusable design system, typed navigation, Home/Search/Library/Settings/Now Playing/Queue interfaces, deterministic development catalog data, local in-memory library actions, and a playback-controller boundary.

It is **not yet a complete replacement for NOVA Music**. In particular, the production InnerTube, libmpv, download, Keychain, SQLite migration, and OAuth integrations are still planned service migrations. The app intentionally keeps those integrations behind typed protocols rather than pretending the current fixture implementation is a live music service.

## Requirements

- macOS 14 or later
- Xcode 15.3 or later (recommended)

## Open and run

1. Open `Cadence/Package.swift` in Xcode.
2. Select the `Cadence` executable scheme.
3. Run on a macOS host.

A Swift/Xcode toolchain is not installed in the current hosted workspace, so this project must be compiled and verified on a Mac with Xcode.

## Structure

```text
Cadence/
├── Package.swift
├── Sources/Cadence/
│   ├── App/          App composition and observable application state
│   ├── Design/       Semantic visual tokens and reusable styles
│   ├── Domain/       Stable models and navigation contracts
│   ├── Services/     Catalog, library, and playback boundaries
│   └── Features/     Native SwiftUI screens and components
├── Tests/CadenceTests/
└── Documentation/
```

## Migration direction

The application will replace the full visible Tauri/Svelte product with native SwiftUI. The first production-safe path is a narrow bridge to the existing Rust catalog/playback engine while native presentation, state, accessibility, media controls, secure persistence, and diagnostics are implemented in Swift. Engine services can be ported to Swift only after fixture and runtime parity are proven.

See `Documentation/NATIVE-SWIFTUI-MIGRATION-MINDMAP.md` for the complete scope, repair backlog, performance plan, and delivery gates.
