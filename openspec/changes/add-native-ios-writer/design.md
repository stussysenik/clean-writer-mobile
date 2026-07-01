# Design — Native iOS Writer with Convex Sync

## Context
Porting a DOM-based custom text editor (contentEditable + overlay highlighting) to native
iOS. Three decisions carry almost all the risk: (1) the editor rendering substrate,
(2) how the JS analysis libraries are replaced, (3) the offline-first sync model. Each is
resolved below with the rejected alternatives noted.

## Decision 1 — Editor substrate: `UITextView` (TextKit 2), not SwiftUI `TextEditor`
SwiftUI's `TextEditor` cannot do per-character attributed coloring driven by analysis, a
custom-rendered cursor with glow, or typewriter scroll-locking. We wrap a `UITextView`
(TextKit 2 layout stack) in a `UIViewRepresentable`.

- Live highlighting via `NSTextStorage`/`NSAttributedString` recomputed on a debounced
  edit signal (not every keystroke) on a background actor, applied on `@MainActor`.
- Custom cursor + typewriter centering via `NSTextLayoutManager` / overriding caret rect
  and scroll insets.
- **Rejected:** pure SwiftUI `TextEditor` (insufficient control); `AttributedString` +
  `Text` (not editable); iOS 18 `TextRenderer` (great for display effects, but the editor
  needs an editable text view underneath).

**Risk mitigation:** spike the representable + highlight-on-background path *first* (Task 2)
before building modes/themes on top. If TextKit 2 caret customization proves too costly,
fall back to TextKit 1 compatibility mode — isolated behind the same representable API.

## Decision 2 — Analysis: native frameworks replace Compromise & Shiki
- **POS tagging** (noun/verb/adjective highlighting, the headline feature): Apple
  `NaturalLanguage` `NLTagger` with `.lexicalClass`. On-device, no network, fast.
- **Code syntax highlighting** (code mode): a Swift highlighter package (`Highlightr`
  wrapping highlight.js, or `Splash` for Swift-only). `Highlightr` covers Shiki's
  many-language breadth; chosen for parity.
- **Word/UTF counting, hashtag/URL/number detection:** `NLTokenizer` + `NSDataDetector` +
  small regex; pure-Swift, unit-testable.
- **Rhyme/syllable (song mode):** port the heuristic to Swift; lowest priority, phased last.
- **Rejected:** bundling a JS engine (JavaScriptCore) to reuse Compromise/Shiki directly —
  heavier, slower, defeats the point of going native.

## Decision 3 — Sync: SwiftData is source of truth, Convex is the sync layer
The editor must never wait on the network. Therefore:

```
[UITextView edits] -> [SwiftData @Model Document]  (instant, offline)
                              │  debounced sync engine
                              ▼
                      [Convex documents table]  <->  [Web PWA convex/react]
```

- **Local model:** SwiftData `Document { id (UUID, stable), title, body, mode, updatedAt,
  deletedAt?, convexId?, dirty: Bool }`. `id` is the cross-platform stable key.
- **Push:** on autosave, mark `dirty`; a sync engine batches dirty docs to a Convex
  `upsertDocument` mutation keyed by stable `id`.
- **Pull:** subscribe to a Convex reactive query (`documents` for the signed-in user);
  upsert into SwiftData.
- **Conflict resolution:** last-write-wins per document by `updatedAt` (acceptable for a
  single-user, multi-device account; not co-editing). Document-level, not field-level.
- **Rejected:** Convex as source of truth (per-keystroke latency, broken offline); CRDgT
  merge (overkill for single user); CloudKit (no shared web access — the whole reason for
  Convex is that the web PWA already needs a JS-reachable backend).

## Decision 4 — Auth: Sign in with Apple → Convex Auth
Single user, multiple devices, plus web. Sign in with Apple is native and free; Convex Auth
accepts the Apple identity token and scopes `documents` queries by user. Web uses the same
Convex Auth provider. **Rejected:** anonymous device sync (can't reconcile web + iOS as the
same user); third-party (Clerk) — unnecessary cost/complexity for one provider.

## Free-tier fit
Workload is single-user document sync: tiny document counts, low function-call volume,
well inside Convex Starter limits. Sync is debounced/batched to keep calls and bandwidth low.

## Phasing (maps to tasks.md)
1. App scaffold + SwiftData model + plain editable editor (offline, no highlighting).
2. Editor spike: TextKit 2 representable + background POS highlighting + custom cursor.
3. Writing modes (typewriter, code+syntax) and 2–3 themes.
4. Convex backend + auth + sync engine.
5. Song mode, remaining themes, export, polish.

## Open Questions
- Exact min iOS version — assuming **18.0** for TextKit 2 + Observation maturity; confirm.
- Highlightr vs Splash for code mode — decide during Task 3 by language-coverage need.
