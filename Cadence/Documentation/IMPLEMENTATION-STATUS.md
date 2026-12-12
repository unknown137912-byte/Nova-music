# Cadence implementation status

## Built in this change

- Stand-alone native macOS Swift Package named **Cadence**.
- SwiftUI app lifecycle and native window shell.
- Observable app model with cancellable catalog/search operations.
- Typed sidebar/navigation routes and sheet state.
- Design tokens and reusable cards, rows, artwork, loading/error/empty states.
- Home, search, library, playlist editor, settings, mini-player, queue, and Now Playing views.
- Domain models plus catalog and playback service boundaries.
- Deterministic bundled catalog data for UI development and tests.

## Deliberately not represented as complete

The bundled catalog and simulated player are development implementations. They make the UI independently reviewable but are not a claim of live service playback. Production integration will replace them behind `CatalogProviding` and `PlaybackEngine` protocols.

## Next implementation slices

1. Build and validate this package on macOS/Xcode; fix compiler and UI issues before widening scope.
2. Add persistent, versioned SQLite storage and Keychain-backed credentials.
3. Add a narrow Rust engine bridge for catalog stream resolution and libmpv playback, with event/cancellation tests.
4. Replace bundled catalog data with the production catalog adapter.
5. Add downloads, lyrics, account authorization, system media controls, accessibility audits, and Instruments budgets.

## Quality constraints already encoded in the design

- No playback polling loop: progress comes from a playback event/tick boundary.
- Search tasks are debounced and cancelled before a newer query begins.
- View state is feature-scoped so a player update does not reload remote catalog content.
- Artwork uses deterministic local artwork treatment until a cancellable, bounded cache is introduced.
- A visible service-state message is shown whenever the current implementation is a development fixture.
