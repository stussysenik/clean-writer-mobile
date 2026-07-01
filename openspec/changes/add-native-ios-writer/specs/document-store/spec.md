# Document Store Capability

## ADDED Requirements

### Requirement: Local document persistence
The app SHALL persist documents locally with SwiftData as the offline source of truth, using
a stable cross-platform `id` (UUID) as the document key.

#### Scenario: Document survives relaunch offline
- **WHEN** the user writes a document offline and force-quits the app
- **THEN** on relaunch the document is present with all content intact

#### Scenario: Stable identity for sync
- **WHEN** a new document is created
- **THEN** it is assigned a stable UUID `id` used as the key across local store and Convex

### Requirement: Autosave
The app SHALL autosave edits to the local store on a debounced interval and on backgrounding,
without an explicit save action.

#### Scenario: Edits saved without manual save
- **WHEN** the user types and then switches apps
- **THEN** the latest content is already persisted locally with an updated `updatedAt`

### Requirement: Markdown export
The app SHALL export a document as a `.md` file via the system share sheet.

#### Scenario: Export to Markdown
- **WHEN** the user chooses export on a document
- **THEN** a `.md` file with the document body is produced and offered through the share sheet
