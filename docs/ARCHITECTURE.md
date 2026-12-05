# READEN architecture

## Scope

READEN is an offline-first digital reading application for Android, iOS,
Windows, and macOS. It bundles approved publication editions with the app and
does not require an account, network connection, or backend service.

The source DOCX documents in `assets/` are publishing source material. They
are not runtime books and must not be registered as Flutter assets. A book only
enters the application after it has approved EPUB and/or PDF editions.

## Layers

```
lib/
  app/                 application composition
  core/                theme, routing, persistence, reusable widgets
  features/            feature-owned presentation and application logic
  content/             catalogue and book-package infrastructure (next phase)
```

Widgets depend on feature-facing repositories and providers. Repositories own
catalogue and database operations. Reader renderers will implement interfaces
in the reader feature so EPUB or PDF packages can be replaced without changing
library, progress, or annotation screens.

## Navigation

The primary destinations are My Library, Continue Reading, Bookmarks, Reading
History, and Settings. READEN uses a bottom navigation bar below 840 logical
pixels and a navigation rail at or above that width. Book details and reader
routes will be nested beneath the catalogue in the next phases.

## Persistence

Drift/SQLite owns durable reader information. Schema version 1 establishes:

- `reader_preferences` for application and per-book settings;
- `reading_progress` with durable renderer locators, percent complete, and
  completion status;
- `bookmarks` with book, edition, locator, optional label, and creation date;
- `annotations` for highlights and notes, including selected text and anchors;
- `reading_history` for reading sessions.

EPUB locations must be renderer-supported durable locations (such as a CFI),
not widget scroll offsets. PDF locations use a page-based locator. A future
edition mapping is optional; READEN must never imply exact position parity
between an EPUB location and PDF page without supplied mapping data.

## Technology choices

- Flutter/Dart for the shared client.
- Riverpod for state composition and testable dependency injection.
- GoRouter for URL-aware navigation and desktop-compatible route handling.
- Drift with its native database opener and platform SQLite libraries for
  SQLite, migrations, and Android/iOS/Windows/macOS setup.

The current Flutter SDK uses Dart 3.11, so dependency ranges are deliberately
limited to compatible package versions. EPUB and PDF packages have not yet
been selected: their evaluation must demonstrate all four target platforms,
image support, search, location restoration, and annotation viability using
the actual publications.

See [the renderer evaluation](RENDERER_EVALUATION.md) for the current candidate
matrix, rejected packages, and required acceptance spike.

## Brand system

The approved READEN colors are defined in `ReadenColors`:

- Midnight Navy: `#101C2C`
- Knowledge Teal: `#20A69A`
- Warm Ivory: `#F7F5EF`
- Graphite: `#252B33`
- Soft Gold: `#D6B779`

`app_icon.png` and `app_name_design.png` are runtime assets. The color-board
PNG is reference material, and is intentionally not bundled.
