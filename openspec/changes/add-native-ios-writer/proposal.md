# Add Native iOS Writer with Convex Sync

## Why
Clean Writer exists today as a React PWA with localStorage and no backend. We want a
**native iOS app** (better text input, offline reliability, system integration) and, for
the first time, a **shared cloud backend** so the existing web PWA and the new iOS app
read/write the same documents. iOS-only for now; Android is out of scope.

The hard part is not CRUD — it is reproducing Clean Writer's *custom text-rendering
engine* (real-time POS highlighting, syntax highlighting, typewriter mode, custom cursor)
in native frameworks, while keeping the app fully usable offline.

## What Changes
- **NEW** native SwiftUI iOS app (iOS 18+) scaffolded with SwiftData persistence.
- **NEW** custom editor capability: a `UITextView` (TextKit 2) wrapped for SwiftUI that
  renders live attributed highlighting and a custom cursor, plus the three writing modes
  (typewriter / code / song).
- **NEW** local document store (SwiftData) as the offline source of truth.
- **NEW** Convex backend (free tier): `documents` schema, queries/mutations, shared by web.
- **NEW** cloud-sync capability: bidirectional sync between SwiftData and Convex with
  last-write-wins-per-document conflict resolution, plus Sign in with Apple → Convex Auth.
- **NEW** native text-analysis: POS tagging via `NaturalLanguage`, code highlighting via a
  Swift highlighter — replacing the web's Compromise/Shiki.
- Web PWA gains a `convex/react` data layer pointed at the same deployment (separate,
  tracked as a follow-up integration task, not full reimplementation).

## Capabilities (spec deltas)
1. `text-editor` — the native editor surface, writing modes, highlighting, cursor.
2. `document-store` — local SwiftData persistence, model, autosave, export.
3. `cloud-sync` — Convex schema, auth, and SwiftData⇄Convex synchronization.

## Impact
- Affected specs: `text-editor` (new), `document-store` (new), `cloud-sync` (new).
- Affected code: greenfield iOS app target; new Convex project; web PWA gains a data layer.
- Risk: editor fidelity (TextKit 2) is the primary technical risk — see `design.md`.

## Out of Scope
- Android. Real-time collaboration / multi-user sharing. Full visual parity of all 9
  themes in v1 (start with 2–3, structured to add the rest). Rewriting the web UI.
