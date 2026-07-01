# Project Context

## Purpose
Native iOS port of **Clean Writer** — a distraction-free writing app with real-time
text analysis. The existing product is a React 19 + TypeScript + Vite PWA
(`stussysenik/clean-writer`) using localStorage. This project builds the native
iOS app and introduces a shared **Convex** backend so the web PWA and iOS app sync
the same documents.

## Tech Stack
- **iOS app:** Swift 6, SwiftUI, SwiftData (local persistence), TextKit 2 / UITextView
  (custom editor via `UIViewRepresentable`), NaturalLanguage framework (POS tagging),
  Observation framework.
- **Backend:** Convex (free Starter tier) — shared by web + iOS.
- **iOS Convex client:** `ConvexMobile` (official `get-convex/convex-swift`), WebSocket
  reactive subscriptions.
- **Auth:** Sign in with Apple → Convex Auth (single user, multi-device).
- **Existing web:** React 19 / Vite / Tailwind / Shiki / Compromise, will add `convex/react`.
- **Min target:** iOS 18 (SwiftData, Observation, TextKit 2, modern `TextRenderer` APIs).

## Project Conventions
- Local store is the **source of truth**; Convex is a sync layer. The editor must work
  fully offline with zero per-keystroke network latency.
- Match modern SwiftUI/SwiftData idioms (see global Swift skills: swiftui-pro,
  swiftdata-pro, swift-concurrency-pro).
- Keep diffs minimal; business logic outside views; UI as a projection of state.

## Native Equivalents for Web Dependencies
| Web (current)        | iOS (native)                          |
|----------------------|---------------------------------------|
| Compromise (NLP/POS) | `NaturalLanguage` `NLTagger`          |
| Shiki (code highlight)| `Highlightr` or `Splash` Swift pkg   |
| localStorage         | SwiftData                             |
| PWA / Vercel         | Native app + Convex deployment        |
| contentEditable DOM  | `UITextView` (TextKit 2) representable|

## Constraints
- Convex must stay within the **free Starter tier** (single user, document-sync workload).
- iOS-only for now; no Android. Web parity maintained via the shared Convex schema.
