# Cloud Sync Capability

## ADDED Requirements

### Requirement: Shared Convex backend
The system SHALL provide a Convex deployment (free Starter tier) with a `documents` table
keyed by the stable document `id` and scoped to the authenticated user, usable by both the
iOS app and the existing web PWA.

#### Scenario: Same document visible to web and iOS
- **WHEN** a signed-in user creates a document on iOS and it syncs
- **THEN** the same document is retrievable by the web PWA for that user via Convex

#### Scenario: Free-tier-safe call volume
- **WHEN** the user edits continuously
- **THEN** sync mutations are debounced/batched so function-call volume stays within free-tier limits

### Requirement: Authentication
The system SHALL authenticate users via Sign in with Apple through Convex Auth, scoping all
document queries and mutations to the signed-in user.

#### Scenario: Sign in with Apple
- **WHEN** the user signs in with Apple
- **THEN** subsequent Convex queries return only that user's documents

#### Scenario: Offline use without sign-in
- **WHEN** the user has not signed in
- **THEN** the app still works fully offline with local documents, deferring sync until sign-in

### Requirement: Bidirectional synchronization
The system SHALL synchronize documents between SwiftData and Convex bidirectionally, with the
local store as source of truth and last-write-wins-per-document conflict resolution by
`updatedAt`.

#### Scenario: Local change pushed to cloud
- **WHEN** a document is edited offline and the device regains connectivity
- **THEN** the dirty document is pushed to Convex and marked clean

#### Scenario: Remote change pulled to device
- **WHEN** the web PWA updates a document
- **THEN** the iOS app receives the change via a reactive query and updates the local store

#### Scenario: Conflicting edits resolved by recency
- **WHEN** the same document was edited on two devices while offline
- **THEN** the version with the later `updatedAt` wins for the whole document on next sync

#### Scenario: Deletion propagates
- **WHEN** a document is deleted on one device
- **THEN** it is tombstoned and removed on other devices and the web after sync
