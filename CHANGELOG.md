# Changelog

## 1.2.0 - 2026-12-14

### Changed

- Listen button disabled on playback in review mode

### Added

- Revert button in review view to undo the last rating
- User can decide to continue reviewing cards after session ends (extended review mode)
- Sentence search using Tatoeba
- Licenses view with open source licenses and information about Tatoeba

### Fixed

- Application name is shown correctly (Vocabulaire) in macOS menu bar
- Local groups are bound to the user account and no longer visible to other accounts
- Increased macOS window size
- Vocabulary list view ignores special characters in sorting

### Removed

- Vocabulary reservation system (backend and frontend)

### Deprecated

- Migration of local groups without owner (assigned to the first account signing in). **Will be removed in v2.0.**
- `reserveVocabularyUpload` is now a no-op. **Endpoint will be removed in v2.0.**

## 1.1.0 - 2026-10-06

### Changed

- Show relative online audio usage instead of absolute

### Added

- Switching the languages in the review
- Pronunciation generation button in review view
- Vocabulary upload reservation
- Settings synchronization across devices
- Listening-only mode in language flipped review mode
- Move vocabulary between different boxes inside a box
- Repeat password field in registration process

### Fixed

- Selecting same language for source and target in group creation
- Last vocabulary in review session flips which leads to flickering
- Overwrite existing audio without warning
- Group download without active subscription

### Removed

_Nothing._

### Deprecated

- Upload vocabulary without reservations. **Will be removed in v2.0.**

## 1.0.0 - 2026-09-15

_First release._