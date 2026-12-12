# NOVA Music — Native SwiftUI Migration Mind Map

**Status:** planning only — no product migration has begun.  
**Source of truth for this map:** the current, directly mounted `ui/src/App.svelte` UI; its actively imported route components; and the active Rust/Tauri backend. Legacy SvelteKit-style routes and uncompiled Rust modules are not treated as shipped features.

---

## 1. Whole-product mind map

```mermaid
mindmap
  root((NOVA Music\nNative macOS app))
    Product goals
      Full native SwiftUI interface
      Current active-feature parity
      Cleaner and corrected interaction design
      Low CPU memory and battery usage
      Reliable playback and downloads
      Secure local account handling
    Scope reality
      Active app
        Home discovery
        Search and browse
        Albums artists playlists
        Library local playlists likes history
        Queue and now playing
        Lyrics
        Downloads
        Google and cookie sign-in
        Settings
      Capability to decide later
        Crossfade and advanced player controls
        Video playback
        Listen Together
        Media controls integrations
      Not first-port scope
        Legacy dummy SvelteKit routes
        Uncompiled Rust stub modules
        Excluded sync server
    Native application
      SwiftUI presentation
        NavigationSplitView
        Home
        Search
        Library
        Playlists
        Artists
        Settings
        Mini player
        Now playing
        Queue
        Sheets dialogs menus
      State and navigation
        Swift Observation
        MainActor view models
        Typed routes sheets alerts
        Event driven player state
      Design system
        Tokens colors typography spacing
        Reusable artwork rows cards buttons
        Accessibility Dynamic Type VoiceOver
        Light dark and high contrast
      Native integration
        Menu bar and dock
        Media keys and Now Playing
        Notifications
        Keychain
        Sandboxed files folders
    Music domain
      Catalog
        Home feeds
        Search suggestions results
        Track album artist playlist views
      Playback
        Resolve stream
        Local audio proxy or native stream source
        libmpv bridge initially
        Queue shuffle repeat volume seek
        Accurate progress events
      Metadata extras
        Timed lyrics plain lyrics
        Artwork cache
        Share copy links
      Downloads
        Resolve download
        Progress cancel retry
        Optional conversion
        Finder reveal
    Data services
      SQLite migrations
      Settings
      History likes playlists
      Download records
      Queue restoration policy
      Keychain credentials
    Network and authentication
      InnerTube transport and parsing
      OAuth PKCE loopback flow
      Cookie sign-in
      Session recovery
      Request caching cancellation backoff
    Quality and operations
      CPU battery memory budgets
      Instruments signposts
      Unit integration UI tests
      Error reporting diagnostics
      Release updater signing
      Privacy and terms review
    Delivery plan
      Product inventory and design spec
      Native foundation
      Service migration bridge
      Feature vertical slices
      Hardening and release
```

---

## 2. Product boundary: what must be rebuilt

### 2.1 Active user experience — required parity target

| Area | What the existing app actively provides | Native SwiftUI destination |
|---|---|---|
| App shell | Directly mounted `App.svelte`, custom sidebar/navigation, player bar, dialogs and responsive content area | `NavigationSplitView` app shell with an adaptive content column, persistent player bar, command/menu support, and native sheets |
| Home | YouTube Music home/recommendation feeds and cards | `HomeView` driven by typed feed sections, skeleton/loading/error/retry states and artwork prefetching |
| Search | Global search, result categories, search route, navigation to content | Search field with debouncing/cancellation, suggestions, typed result sections, keyboard navigation and empty/error states |
| Browsing | Albums, artists, playlists and track actions | Typed detail views with reusable metadata header, play/shuffle controls, track list, contextual menus and navigation |
| Library | Local playlists, locally liked tracks, listening history and taste recommendations | `LibraryView` with explicit local/offline status, editing flows, sort/filter/search and empty states |
| Queue | In-memory playback queue, insert/remove/reorder/play-next interactions | Native queue panel with drag reorder, accessibility actions, queue persistence policy, clear item-state feedback |
| Playback | Resolve audio, play/pause, seek, volume, next/previous, polling plus player events | Event-driven `PlaybackController`; mini player and full Now Playing screen; system media controls; no periodic UI polling loop |
| Lyrics | YouTube timed/plain lyric lookup, LRCLIB fallback and displayed synchronized lyrics | Timeline-based lyrics view, follow-current-line toggle, source/error labels and a lightweight static-text fallback |
| Downloads | Resolved-stream download, optional FFmpeg conversion, management actions | Downloads center with queued/running/paused/failed/completed state, cancellation/retry, progress display and Finder reveal |
| Account | Google installed-app OAuth flow, manual SAPISID cookie sign-in and sign-out | Native web/auth presentation, secure Keychain storage, account status and clear recovery/error messaging |
| Settings | App preferences, download/auth appearance and integrations controls—some current controls are visual-only | Settings scenes where every exposed setting has working persistence and a defined system effect; unsupported controls are excluded rather than simulated |

### 2.2 Existing code that is **not** evidence of a working feature

These items must be triaged and explicitly accepted, redesigned, or excluded; they must not be ported merely because files exist:

- Legacy SvelteKit-style pages (`+layout`, old library, lyrics, now-playing, queue, playlist, auth and history pages): they are not mounted by the current app shell and some contain dummy/TODO behavior.
- Backend feature-named Rust files such as Discord, Last.fm, hotkeys, tray, media session, local music, Listen Together, video proxy and notifications: they are unreferenced stubs in the active binary.
- The excluded `sync-server` and its newer nested protocol: substantial code exists, but it is not in the active workspace and conflicts with the active protocol crate.
- Player capabilities not exposed by the current app—crossfade, pitch, loop/repeat, video surface, playlist lookahead and upstream HTTP proxy configuration.
- UI-only settings for items such as Hotkeys, Discord, Last.fm, language selection and much of the visual theme selection.

**Planning rule:** active behavior earns parity priority. Unshipped or incomplete code becomes a separately approved feature—not an implied requirement.

---

## 3. Target native architecture

```text
┌─────────────────────────────────────────────────────────────────┐
│                        NovaMusicApp (SwiftUI)                    │
│ App lifecycle • Commands • Settings scene • Menu bar • Routing  │
└──────────────────────────────┬──────────────────────────────────┘
                               │
┌──────────────────────────────▼──────────────────────────────────┐
│                        Presentation layer                       │
│ SwiftUI views • @Observable feature models • Design system      │
│ Accessibility • Async loading states • Native sheets / menus    │
└──────────────┬──────────────────────────────┬───────────────────┘
               │                              │
┌──────────────▼───────────────┐  ┌───────────▼───────────────────┐
│          Domain layer         │  │        Native platform         │
│ Track / Album / Artist /      │  │ MediaRemote / Now Playing     │
│ Playlist / Queue / Lyrics /   │  │ Keychain • File access        │
│ Account / Download models     │  │ Notifications • OS logging    │
└──────────────┬───────────────┘  └───────────────────────────────┘
               │
┌──────────────▼──────────────────────────────────────────────────┐
│                         Service layer                            │
│ Catalog • Search • Auth • Playback • Lyrics • Downloads • DB    │
│ cancellation • retries/backoff • cache policy • error taxonomy  │
└──────────────┬──────────────────────────────────────────────────┘
               │
      ┌────────▼────────┐                 ┌───────────────────────┐
      │ Migration bridge │                 │ Eventually Swift core │
      │ Rust core via a  │                 │ if separately approved│
      │ narrow C/UniFFI  │                 │ after parity/testing  │
      │ boundary         │                 └───────────────────────┘
      └────────┬────────┘
               │
┌──────────────▼──────────────────────────────────────────────────┐
│ Existing proven native-capable engine candidates                 │
│ InnerTube client/parser • stream resolving • audio proxy •       │
│ libmpv playback • SQLite data model                              │
└─────────────────────────────────────────────────────────────────┘
```

### 3.1 Recommended implementation decision

The first deliverable should be a **fully native SwiftUI macOS application**, not a web view or a Tauri wrapper. To keep risk, battery use and feature regressions controlled, the recommended migration is:

1. **Replace the entire visible app with SwiftUI.** All navigation, UI state, dialogs, settings and user interactions become Swift.
2. **Initially reuse the mature Rust engine through a small, typed bridge** for stream resolution/InnerTube parsing and the libmpv playback path. This avoids an untested, simultaneous reimplementation of YouTube protocol behavior, ciphers, player behavior and auth.
3. **Move backend services to Swift only when each service has parity tests and a measured benefit.** A later all-Swift core is possible, but should be a separate, deliberate phase—not a hidden rewrite inside the UI migration.

This is the safest interpretation of “native SwiftUI”: the product is genuinely native to the user and the entire frontend is SwiftUI, while existing core functionality is migrated responsibly. If the requirement is **zero Rust in the eventual binary**, that is a larger explicit scope: the map supports it, but it should be approved after the native UI is stable.

### 3.2 Swift module/package shape

| Module | Responsibility | Important design constraints |
|---|---|---|
| `NovaMusicApp` | App entry, scenes, command groups, dependency composition | No service/network logic in `App` or view bodies |
| `NovaDesignSystem` | Colors, typography, spacing, motion, reusable controls and artwork components | One visual language; support dark/light/high contrast and Dynamic Type |
| `NovaDomain` | Sendable domain models, IDs, errors and service protocols | Independent of SwiftUI, mpv, SQLite and network frameworks |
| `NovaFeatures` | Home, search, detail, library, queue, player, lyrics, downloads, account and settings screens | Feature view models own cancellation and transient screen state |
| `NovaPlayback` | Playback state machine, stream hand-off, queue operations, progress/events, media controls | One owner of player lifetime; event stream is throttled for UI only |
| `NovaCatalog` | InnerTube requests, parse mapping, response cache and retry/backoff | Actor-isolated client; token/session errors retain useful status information |
| `NovaStorage` | SQLite migrations, repositories, download index and cache pruning | Versioned migrations, transactions and background I/O |
| `NovaAuth` | OAuth PKCE, callback handling, cookie auth and Keychain access | Tokens/cookies never stored in plaintext SQLite settings |
| `NovaDownloads` | Download queue, progress, retry/cancel, conversion hand-off and file organization | Bounded concurrency, resumability when feasible and user-visible file failures |
| `NovaRustBridge` (transitional) | Narrow FFI API for only retained Rust capabilities | No UI types across FFI; async/cancellation/error boundaries documented and tested |
| `NovaDiagnostics` | Unified logging, privacy-safe diagnostics, Instruments signposts and feature flags | No secrets, cookies, authorization headers or personal listening data in logs |

---

## 4. Screen and interaction mind map

```mermaid
flowchart TD
  App[NOVA Music macOS app] --> Sidebar[Sidebar / navigation]
  App --> Mini[Persistent mini player]
  App --> Overlay[Sheets, alerts, contextual menus]

  Sidebar --> Home[Home]
  Sidebar --> Search[Search]
  Sidebar --> Library[Library]
  Sidebar --> Playlists[Playlists]
  Sidebar --> Artists[Artists]
  Sidebar --> Downloads[Downloads]
  Sidebar --> Settings[Settings]

  Home --> Feed[Feed sections]
  Home --> CardActions[Play / Shuffle / Add to queue / Save]
  Search --> Suggestions[Debounced suggestions]
  Search --> Results[Tracks / albums / artists / playlists]
  Results --> Detail[Native detail screen]
  Library --> Likes[Liked tracks]
  Library --> History[History]
  Library --> LocalLists[Local playlists]

  Mini --> NowPlaying[Full Now Playing]
  Mini --> Queue[Queue panel]
  NowPlaying --> Lyrics[Synced lyrics]
  NowPlaying --> Playback[Play pause seek volume]
  Queue --> QueueOps[Reorder / remove / play next / clear]

  Overlay --> TrackMenu[Track action menu]
  Overlay --> Auth[Sign in / sign out]
  Overlay --> EditList[Create / rename / delete playlist]
  Overlay --> DownloadSheet[Download quality / conversion / destination]
```

### 4.1 Visual and UX rules

- Retain the recognizable NOVA Music information architecture and music-first feel, but use macOS conventions where they improve discoverability.
- Replace fragile custom navigation with typed state: a selected sidebar destination plus explicit routes for album, artist, playlist and search result destinations.
- Use a consistent three-state contract for every remote section: **loading / content / recoverable error**. Empty data is not an error.
- Make every visual control either functional, clearly unavailable with an explanation, or absent. No placeholder settings toggles.
- Provide keyboard navigation and shortcuts for common playback/search operations; do not claim global media-hotkey support until native integration is implemented and tested.
- Add VoiceOver labels, logical focus order, Dynamic Type-safe track rows and non-color-only state indicators.
- Respect Reduce Motion and avoid indefinite decorative animation.
- Adopt native context menus and swipe/keyboard alternatives without hiding essential actions only in hover UI.

### 4.2 Core reusable UI components

- `ArtworkImage`: memory/disk cached, cancellable loads, fixed aspect behavior, color placeholder, accessibility text.
- `TrackRow`: title/subtitle/artists, duration, explicit unavailable state, play indicator and adaptive action menu.
- `TrackActionsMenu`: queue, playlist, like/unlike, download, copy/share and artist actions; each item reflects actual capability.
- `SectionHeader`, `MediaCard`, `DetailHeader`, `MetadataPill`, `EmptyState`, `ErrorState`, `LoadingSkeleton`.
- `PlaybackControls`: shared by mini player and Now Playing; no separate competing playback state.
- `QueueView`, `LyricsView`, `DownloadRow`, `AccountStatusCard`.
- `NOVATheme`: semantic colors/tokens instead of view-local hard-coded colors.

---

## 5. Service migration map

### 5.1 Catalog, stream resolution and networking

| Existing reality | Native plan | Required correction / decision |
|---|---|---|
| Mature active Rust InnerTube crate has endpoint models/parsers, client identities and fixtures | Preserve via bridge at first or port endpoint-by-endpoint behind Swift protocols | Build fixture/contract tests before swapping an implementation |
| `resolve_audio` tries VISIONOS, then TVHTML5_SIMPLY, then rustypipe fallback | Make `StreamResolver` return a typed, expiring stream descriptor and explicit resolution source | Test each strategy; do not silently treat unsupported client/PoToken behavior as healthy |
| TVHTML5_SIMPLY configuration requires signature timestamp and PoToken but the active command supplies neither | Keep disabled until fully wired/tested, or provide required values through an approved resolver implementation | Prevent avoidable fallback work and unclear errors |
| HTTP transport converts non-success response to a generic error before status-specific session recovery can inspect 401/403 | Preserve HTTP status plus response context in error types | Test cookie/session expiry, retry policy and sign-in recovery paths |
| Tauri starts a tokenized loopback audio proxy and mpv reads bounded upstream ranges | Keep only if it is required by the player/stream source; otherwise evaluate a safe native stream hand-off | Proxy must stay local, validate token/range/host behavior and add cancellation/lifetime cleanup |

### 5.2 Playback

| Requirement | Native design |
|---|---|
| One truthful playback state | A `PlaybackController` owned at app lifetime publishes a small async event stream: item changed, state, position, duration, buffer/error, volume and queue change. |
| Low UI wakeups | Progress updates occur only while actively playing and are throttled to a visually adequate cadence; scrubbing owns temporary local state. The old 900 ms full-state polling loop is removed. |
| Queue operations | Serialize all mutations through an actor/state machine. The current item, pending item and queue order change transactionally. |
| mpv behavior | Initial native bridge uses a dedicated queue/thread boundary and never blocks the main actor. Map only needed events to Swift. Keep crossfade/video dormant until their user experience is designed and tested. |
| System behavior | Add Now Playing metadata and play/pause/next/previous command handling after core player parity. Media key support is a verified feature, not an assumed checkbox. |
| Failures | Show a meaningful per-track error and recovery action; failed resolving must never leave controls falsely “playing.” |

### 5.3 Storage and downloads

| Area | Native implementation direction |
|---|---|
| Local data | Maintain a single SQLite schema owned by `NovaStorage`, with numbered, transactional migrations and migration tests. |
| Library | Repository APIs for liked tracks, history, playlists and playlist items. Avoid schema-stale/placeholder methods. |
| Queue | Decide explicitly: either persist/restore a lightweight queue snapshot or document that queues do not survive relaunch. Do not present a false persisted queue. |
| Downloads | A dedicated bounded-concurrency queue persists record state and destination metadata. Each job supports cancellation, retry and cleanup. |
| FFmpeg conversion | Gate behind detected capability and a clear user setting. It must execute off-main, capture safe failure output, and avoid unbounded CPU/battery use. |
| Cache | Separate artwork/metadata/stream caches. Give each a byte/age budget, LRU/expiry policy and user-facing clear action. |

### 5.4 Authentication and privacy

| Requirement | Target behavior |
|---|---|
| Google OAuth | Native authorization presentation with PKCE and validated loopback/callback state. The read-only scope remains visible to the user. |
| Cookie sign-in | Explicit manual import path with clear privacy warning and immediate validation result. |
| Secret storage | OAuth tokens, SAPISID cookie material and related credentials use Keychain, never plaintext SQLite settings. |
| Account model | Show exactly what is connected and when a session needs renewal. Do not expose “switch account” until it works. |
| Logging | Remove/redact credentials, cookie values, auth headers, signed URLs and personally revealing listen history from diagnostics. |

---

## 6. Performance, CPU, memory and battery map

“Optimized” must be measured rather than asserted. The migration should establish an instrumented baseline before changing behavior, then enforce regression budgets per release build.

```mermaid
flowchart LR
  Measure[Instruments + os_signpost baseline] --> Identify[Identify wakeups / I-O / decode / network cost]
  Identify --> FixUI[UI: observation, view identity, drawing]
  Identify --> FixNet[Network: cancel, coalesce, cache]
  Identify --> FixPlayer[Playback: event rate, buffering, proxy]
  Identify --> FixDisk[Disk: batched DB, caches, downloads]
  FixUI --> Test[Automated performance scenarios]
  FixNet --> Test
  FixPlayer --> Test
  FixDisk --> Test
  Test --> Gate[Release performance budget gate]
```

### 6.1 Non-negotiable engineering rules

1. **No polling architecture for app state.** Replace the current 900 ms playback polling with event delivery and a rendering-only progress ticker that stops when paused/backgrounded.
2. **The main actor is for UI state, never blocking I/O.** Database, artwork decode, parsing, conversion and network work use actors/tasks appropriate to their data ownership.
3. **Every feature task is cancellable.** A changing search query, closed detail screen or replacement stream cancels stale work instead of allowing hidden CPU/network use.
4. **Bound every queue.** Artwork decode, catalog requests, downloads, conversions, proxy requests and SQLite writers get explicit concurrency/back-pressure limits.
5. **Deduplicate and cache.** Coalesce identical in-flight artwork/catalog requests; cache with expiry; prefetch only the near-visible window; cancel offscreen prefetches.
6. **Minimize redraw scope.** Small observable models and stable IDs prevent the entire app or long track lists from refreshing on a position tick.
7. **Avoid needless audio work.** No visualizer/video/advanced audio pipeline runs when the feature is not visible or enabled. Pause work when playback stops.
8. **Make diagnostics cheap and safe.** Use `Logger`/signposts with disabled-level costs near zero; never log full response bodies or secrets.

### 6.2 Measurement suite

| Scenario | Measure | Acceptance approach |
|---|---|---|
| Idle, no playback | CPU wakeups, memory, network activity | No periodic network/player polling; no unexplained sustained CPU use |
| Music playing with mini player | CPU, wakeups, render work, player events | Event rate bounded; UI progress does not rebuild the catalog/sidebar |
| Full Now Playing + lyrics | Main-thread responsiveness, text layout/draw, memory | Timed lyric updates remain smooth with no runaway layout/recomputation |
| Rapid search typing | request count, cancellation, latency, memory | Only latest query matters; stale requests cancel/coalesce |
| Long scrolling feeds | image decode/cache memory, dropped frames | Bounded artwork cache and image requests; smooth scroll at target hardware |
| Download and conversion | CPU/battery, disk, UI responsiveness | Bounded background job concurrency; playback/UI remain responsive |
| Sleep/wake and network loss | retry behavior, wakeups, player recovery | No busy retry loops; clear user recovery state |

Initial numeric budgets should be set **after profiling a release build on the agreed minimum supported Mac**. The project must record device, macOS version, media/network fixture and measurement method with each budget; arbitrary numbers before a baseline would be misleading.

---

## 7. Confirmed repair backlog

These are source-observed issues or risks to fix/close during the migration—not claims that runtime testing has already reproduced them.

### P0 — correctness, trust and release blockers

- **Secrets in plaintext local settings:** migrate account secrets to Keychain and safely remove/migrate legacy copies.
- **Broken status-aware session healing path:** retain HTTP response status through transport errors so 401/403 logic can actually work; cover with tests.
- **Incomplete audio strategy wiring:** do not attempt the configured TVHTML5_SIMPLY path without its required signature timestamp/PoToken inputs.
- **Release updater configuration:** replace placeholder updater owner/endpoint and add release verification before distribution.
- **Database migration safety:** introduce schema versions, forward migration tests and recovery/backup behavior.

### P1 — user-visible reliability and honest UI

- Replace fake/visual-only settings with working implementations or remove them.
- Replace legacy dummy pages rather than porting their simulated states.
- Make download lifecycle, local file failures, interrupted network and expired stream URLs recoverable and visible.
- Decide and implement queue-after-relaunch behavior.
- Verify every Track Actions menu action across track/album/artist/playlist contexts.
- Build one navigation/route model; no parallel unused route system.
- Add robust empty/loading/retry states to every remote feed/detail screen.

### P2 — enhancements only after the core is solid

- Crossfade, speed/pitch, gapless lookahead, repeat modes and native video rendering.
- Menu bar mini controller, notifications, comprehensive media-key support.
- Real Hotkeys, Discord and Last.fm integrations.
- Listen Together—only after protocol/server architecture is unified and tested; not a cosmetic UI port.
- Local music scanning and advanced theme/language support.

---

## 8. Delivery roadmap — no implementation has started

### Phase 0 — Product and migration contract

**Outcome:** a buildable specification that prevents a cosmetic rewrite from losing working behaviors.

- Freeze a screenshot/video inventory of the active app at representative screen sizes and states.
- Write a feature matrix: active parity / redesign / later / rejected, owner and acceptance test for every current UI control and backend command.
- Confirm macOS minimum version, Apple Silicon/Intel support, sandbox/distribution channel, code-signing/updater plan and whether “native” permits the transitional Rust core.
- Establish legal/privacy review for the service integration, auth and downloaded media behavior.
- Profile current release behavior where it can run; record baselines and test fixtures.
- Produce the final native information architecture and visual token spec.

**Exit gate:** written approval of scope decisions, especially Rust bridge vs zero-Rust final binary and whether P2 integrations belong in v1.

### Phase 1 — Native foundation

**Outcome:** an empty-but-real SwiftUI app with correct native conventions and testable foundations.

- Create Swift project/package structure and deterministic build configuration.
- Implement app shell, design tokens, sidebar, window settings, route state, standard loading/error/empty components and test fixtures.
- Set up `swift-testing`/XCTest unit and UI tests, code formatting/linting, CI archive checks and release configuration.
- Add unified logging, privacy redaction and Instruments signposts.
- Establish Keychain wrapper and versioned SQLite migration layer.

**Exit gate:** app archives/runs reliably; navigation and visual baselines exist; no secrets in test logs; base performance harness runs.

### Phase 2 — Core services and playback bridge

**Outcome:** native screens can use dependable typed services.

- Create domain models and service protocols.
- Bridge or port catalog/search/detail APIs behind fixture-tested adapters.
- Bridge mpv/playback at a narrow boundary; implement the native `PlaybackController` event model.
- Implement auth and secure persistence migration.
- Implement local library/history/likes/playlists with schema migration tests.
- Replace polling with active-player events and bounded rendering ticks.

**Exit gate:** a native test harness can sign in (where applicable), browse fixture/live-approved content, play a track and recover from controlled errors.

### Phase 3 — Feature vertical slices

Build a complete user journey at a time rather than isolated screens:

1. Home → detail → play → mini player → queue.
2. Search → suggestions/results → detail → Track Actions.
3. Library → like/history/local playlist create/edit → playback.
4. Now Playing → seek/volume/queue → timed/plain lyrics.
5. Download → lifecycle/progress/cancel/retry → Finder/file error state.
6. Account/settings → OAuth/cookie auth → sign-out/renewal and only working preferences.

**Exit gate per slice:** visual review, VoiceOver/keyboard review, functional automated tests, offline/error state test, and performance sample.

### Phase 4 — Hardening, polish and release

**Outcome:** safe distribution-quality native application.

- Test network loss, stream expiry, session expiry, restart, sleep/wake, database migration, corrupted cache, disk full and download failure paths.
- Perform memory leak, retain cycle, thread-sanitizer and main-thread responsiveness reviews.
- Compare native UI against approved visual behavior; repair layout, focus, contrast and localization readiness issues.
- Run CPU/battery profiling scenarios against agreed budgets and fix regressions.
- Validate signed archive, updater configuration, first launch, auth callback and clean-install/upgrade paths.

**Exit gate:** every v1 parity item has a passing acceptance test or an explicit approved exclusion; release checklist is signed off.

### Phase 5 — Optional advanced capabilities

Only begin after Phase 4. Each gets a separate design/implementation/test decision: advanced playback controls, video, system integrations, social scrobbling/presence, local music and Listen Together.

---

## 9. Testing and acceptance map

| Layer | Required checks |
|---|---|
| Domain | Queue ordering/state machine, URL/ID mapping, playback errors, lyrics timeline, download state transitions, repository behavior |
| Service | Recorded catalog/parser fixtures; auth expiry; HTTP status preservation; backoff/cancellation; SQLite migration upgrade paths; file-system failure handling |
| Bridge | FFI ownership, cancellation, error conversion, player event ordering and no main-thread blocking |
| UI | Navigation, player controls, Track Actions, playlist edit flows, lyrics behavior, download lifecycle, account recovery and settings persistence |
| Accessibility | VoiceOver labels/values/actions, keyboard focus/order, Dynamic Type, contrast and Reduce Motion |
| Performance | Idle/play/search/scroll/download/sleep-wake Instruments scenarios with recorded baseline and budget |
| Release | Archive/notarization/signing/updater checks, clean install and upgrade migration, privacy-log inspection |

### Definition of done for a migrated feature

A feature is done only when it:

1. Has an approved native user flow and a clear empty/loading/error state.
2. Works against the intended service with cancellation and recoverable failure behavior.
3. Is keyboard and VoiceOver accessible.
4. Does not expose secrets in logs or storage.
5. Has tests at the appropriate domain/service/UI layer.
6. Meets its measured CPU, memory and responsiveness budget on the agreed target hardware.
7. Has no simulated control or undocumented unsupported action.

---

## 10. Decisions needed before implementation starts

These choices affect architecture, schedule and what “everything” means. They are intentionally not assumed.

1. **Target:** macOS-only first (recommended from current release configuration), or simultaneous iPhone/iPad support?
2. **Deployment floor:** what minimum macOS version and whether Intel Macs must be supported?
3. **Native core boundary:** is the staged SwiftUI + Rust-engine bridge acceptable, or is a zero-Rust final binary required from day one?
4. **Feature scope for v1:** do advanced player controls, video, Listen Together, Discord, Last.fm, hotkeys and local music belong in v1, or should verified core playback/library/downloads ship first?
5. **Visual direction:** exact current visual parity first, or a careful macOS-native redesign that preserves content hierarchy and brand?
6. **Distribution:** direct signed/notarized app, Mac App Store constraints, or both? This determines sandboxing, updater and FFmpeg/player packaging choices.
7. **Account/data migration:** should existing users’ local database/playlists/history/download records be imported from the Tauri app on first launch?

---

## 11. Start order when implementation is approved

1. Answer the seven decisions above and lock the v1 feature matrix.
2. Build Phase 1 native foundation and visual shell; do **not** port inactive legacy/stub features.
3. Implement the playback/catalog bridge and one complete Home-to-Playback vertical slice.
4. Add remaining active flows in priority order, with testing and profiling gates after each slice.
5. Resolve P0/P1 repairs before adding P2 enhancements.

This plan deliberately does **not** begin the Swift migration until approval is given.
