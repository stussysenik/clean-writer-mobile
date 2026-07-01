# Tasks — Add Native iOS Writer with Convex Sync

## 1. Scaffold (foundation)
- [x] 1.1 Create SwiftUI iOS app target (iOS 18+), Swift 6 mode, with FlowDeck build config
- [x] 1.2 Define SwiftData `Document` model (`id` UUID, title, body, mode, updatedAt, deletedAt?, convexId?, dirty)
- [x] 1.3 Document list + create/open/delete screens backed by `@Query`
- [x] 1.4 Plain editable editor view (no highlighting yet) wired to SwiftData autosave
- [x] 1.5 Verify: type offline, relaunch, content persists (verified on iPhone 17 Pro Max sim — doc survived cold relaunch with full content)

## 2. Editor spike (highest-risk first)
- [x] 2.1 `UITextView` (TextKit 2, `usingTextLayoutManager: true`) `UIViewRepresentable` with two-way binding to `body`
- [x] 2.2 Debounced (280ms) edit signal → `Task.detached` computes `POSToken` ranges off-main
- [x] 2.3 Apply attributes on `@MainActor` without moving caret/selection (caret restored; verified no jump on continuous typing)
- [x] 2.4 POS highlighting via `NaturalLanguage` `NLTagger` (.lexicalClass) — noun/verb/adjective
- [x] 2.5 Custom blinking glow cursor (`GlowCaretTextView`); caret rect override confirmed working in TextKit 2
- [x] 2.6 Verify: rapid typing stays responsive; highlights settle on pause (verified on sim — continuous burst, caret stable, colors settled). NOTE: analysis unit tests still TODO.

## 3. Writing modes + themes
- [ ] 3.1 Typewriter mode: line centering + backspace disabled
- [ ] 3.2 Code mode: monospace, line numbers, syntax highlighting (Highlightr or Splash — decide here)
- [ ] 3.3 Word/UTF count, hashtag/URL/number detection (`NLTokenizer` + `NSDataDetector`)
- [ ] 3.4 Strikethrough on selection; H1–H4 + todo-checkbox markdown styling
- [ ] 3.5 Theme system + 2–3 presets (Blueprint, Midnight, Sepia); live recolor
- [ ] 3.6 Markdown `.md` export via share sheet
- [ ] 3.7 Verify: each mode and theme tested manually; analysis covered by unit tests

## 4. Convex backend + sync
- [ ] 4.1 Create Convex project (free Starter); `documents` schema keyed by stable `id`, user-scoped
- [ ] 4.2 `upsertDocument`, `deleteDocument` mutations; `listDocuments` reactive query
- [ ] 4.3 Sign in with Apple → Convex Auth; scope queries to user
- [ ] 4.4 Add `ConvexMobile` Swift client; connect + subscribe
- [ ] 4.5 Sync engine: push dirty docs (batched/debounced); pull via reactive query; LWW by `updatedAt`
- [ ] 4.6 Tombstone deletions; reconcile on reconnect
- [ ] 4.7 Wire web PWA `convex/react` to the same deployment (parity smoke test)
- [ ] 4.8 Verify: offline edit → reconnect pushes; web edit → iOS pulls; conflict picks latest; free-tier call volume sane

## 5. Polish
- [ ] 5.1 Song mode: syllable counting + rhyme grouping (port heuristic to Swift)
- [ ] 5.2 Remaining theme presets + customizer
- [ ] 5.3 Golden-ratio spacing pass; accessibility (Dynamic Type, VoiceOver labels)
- [ ] 5.4 Final verify: full offline→online cycle, all modes, exports, on device via FlowDeck
