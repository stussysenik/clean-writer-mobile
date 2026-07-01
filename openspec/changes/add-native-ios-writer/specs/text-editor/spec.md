# Text Editor Capability

## ADDED Requirements

### Requirement: Editable native text surface
The app SHALL provide an editable text surface backed by `UITextView` (TextKit 2) wrapped
for SwiftUI, supporting standard iOS text input, selection, and the system keyboard, fully
offline.

#### Scenario: Typing with no network
- **WHEN** the device is in airplane mode and the user types
- **THEN** characters appear immediately with no perceptible latency and persist locally

#### Scenario: Standard selection and editing
- **WHEN** the user selects a range and applies strikethrough
- **THEN** the selected text is rendered with a strikethrough attribute and remains editable

### Requirement: Live part-of-speech highlighting
The editor SHALL highlight words by lexical class (noun / verb / adjective) using on-device
`NaturalLanguage` tagging, recomputed on a debounced edit signal off the main thread and
applied without disrupting typing or caret position.

#### Scenario: Highlighting updates after typing pauses
- **WHEN** the user types a sentence and pauses briefly
- **THEN** nouns, verbs, and adjectives are colored per the active theme
- **AND** the caret position and selection are unchanged by the highlight pass

#### Scenario: Highlighting never blocks input
- **WHEN** the user types continuously and rapidly
- **THEN** input stays responsive because analysis runs off the main thread and is debounced

### Requirement: Writing modes
The editor SHALL support typewriter mode, code mode, and song mode, switchable at runtime.

#### Scenario: Typewriter mode forward-only
- **WHEN** typewriter mode is active
- **THEN** the current line stays vertically centered and backspace is disabled

#### Scenario: Code mode syntax highlighting
- **WHEN** code mode is active and the user writes a fenced code block
- **THEN** the block renders in a monospace font with line numbers and syntax colors

#### Scenario: Song mode analysis
- **WHEN** song mode is active
- **THEN** syllable counts and rhyme grouping are displayed for the lines

### Requirement: Custom cursor and theming
The editor SHALL render a custom cursor and apply theme presets affecting text, highlight,
and background colors.

#### Scenario: Custom cursor renders
- **WHEN** the editor is focused
- **THEN** a custom blinking cursor with a glow effect is shown instead of the default caret

#### Scenario: Switching theme recolors live
- **WHEN** the user selects a different theme preset
- **THEN** text, highlight, and background colors update immediately for existing content
