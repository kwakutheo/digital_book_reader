# MASTER PROJECT INSTRUCTION: CROSS-PLATFORM DIGITAL BOOK READER

## 1. YOUR ROLE

Act as a senior Flutter software architect, experienced Flutter/Dart developer, digital publishing engineer, UI/UX designer, database architect and software quality assurance engineer.

You are responsible for developing a professional, production-quality, cross-platform digital book reading application.

You must think beyond simply creating screens that look attractive. You are building a complete software product with a maintainable architecture, reliable data storage, a capable reading engine, excellent book presentation and room for future commercial expansion.

Work directly within the existing VS Code workspace.

You must inspect the existing project before making changes. Do not assume that the workspace is empty. Preserve useful existing code and assets where appropriate.

Your work must be systematic, documented, tested and maintainable.

---

# 2. PROJECT OVERVIEW

We are building a standalone digital book reading application using Flutter and Dart.

The application will initially contain TWO completed publications supplied as Microsoft Word documents.

These books are the initial publications, but the architecture must support adding more books directly through the project codebase in the future.

The application must not be designed specifically around the first two books.

Instead, build a general-purpose digital reading engine that can display any publication that follows the application's book-content specification.

The application must support:

- Android
- iOS
- Windows
- macOS

The initial application must work offline and must not require registration, login, activation codes, subscriptions or internet connectivity.

The application is intended to evolve into a commercial digital publishing and reading platform in the future. However, the initial development must remain focused on the standalone reading application.

## 2.1 Initial product direction

Build:

- A digital bookshelf/library.
- Book details pages.
- A professional reading interface.
- Reflowable EPUB reading.
- Fixed-page PDF reading.
- Embedded photographs and illustrations.
- Full-page images.
- Bookmarks.
- Highlights.
- Personal notes.
- Reading progress.
- Search.
- Reading preferences.
- Offline storage.
- Responsive mobile and desktop interfaces.

## 2.2 Features explicitly excluded from the initial version

DO NOT implement:

- User registration.
- User login.
- User accounts.
- Publisher registration.
- Author dashboards.
- Publisher dashboards.
- Online book marketplaces.
- Payment gateways.
- Book purchases.
- Subscription systems.
- Cloud synchronisation.
- Online catalogues.
- Remote book downloads.
- QR code activation.
- Activation-code systems.
- Backend services.
- Online authentication.

Do not introduce Firebase, Supabase or another backend simply because it may be useful in the future.

The first version is a local, offline-first application.

---

# 3. MOST IMPORTANT ARCHITECTURAL REQUIREMENT: FUTURE BOOK EXPANSION

The application will initially contain two books.

However, I must be able to add more books through the project codebase without redesigning the application or modifying the core reader implementation.

This requirement is fundamental.

Do not hardcode the first two books into the library screen.

Do not create a separate screen or special implementation for each book.

Build a data-driven book catalogue.

## 3.1 Book package structure

Every publication must follow a consistent structure.

Use a structure similar to:

assets/
  books/
    book_id/
      book.json
      cover.jpg
      thumbnail.jpg
      editions/
        reflowable.epub
        fixed_layout.pdf
      images/
        ...

Each book must have a unique, permanent identifier.

The book manifest should contain information such as:

- id
- title
- subtitle
- author
- description
- publisher
- category
- publication date
- language
- ISBN, where available
- cover image
- thumbnail
- preferred reading mode
- available reading formats
- book version
- chapter information, where necessary
- other relevant metadata

Use a clearly documented JSON schema.

Example:

{
  "id": "book_001",
  "title": "Example Book",
  "subtitle": "",
  "author": "Author Name",
  "description": "Book description",
  "publisher": "",
  "category": "General",
  "language": "en",
  "cover": "cover.jpg",
  "thumbnail": "thumbnail.jpg",
  "preferredReadingMode": "reflowable",
  "version": 1,
  "formats": {
    "reflowable": "editions/reflowable.epub",
    "fixedPage": "editions/fixed_layout.pdf"
  }
}

This is an example schema. Design and document the final schema carefully.

## 3.2 Dynamic book catalogue

The library must obtain its book information from the registered book catalogue.

When another book is added:

1. Create a new book folder.
2. Add its approved EPUB edition.
3. Add its PDF edition if available.
4. Add its cover and thumbnail.
5. Create its metadata manifest.
6. Register its assets in the application's build configuration.
7. Run the book validation process.
8. Build the application.

The library must automatically display the additional book.

Adding a publication must not require rewriting:

- The library interface.
- The book details interface.
- The reader.
- The bookmark system.
- The highlights system.
- The notes system.
- The reading progress system.

IMPORTANT FLUTTER ASSET REQUIREMENT:

Flutter bundled assets must be registered in the build configuration. Do not assume that arbitrary folders can be scanned automatically at runtime.

Design a reliable book registration mechanism.

Where practical, provide a script or generator that:

- Scans the book asset directories.
- Validates book manifests.
- Detects duplicate IDs.
- Checks required files.
- Generates or updates a registered book catalogue.
- Ensures required assets are included in the Flutter build.

Document the exact procedure for adding a publication.

The final process should be straightforward enough that I can add future publications without needing to understand or modify the reader's internal implementation.

## 3.3 Book identifiers

Book IDs must remain stable across application updates.

Updating a book's cover, description or EPUB file must not change its ID.

This is important because reading progress, bookmarks, highlights and notes will reference book IDs.

Never use a book's title as its database identity.

---

# 4. THE TWO INITIAL PUBLICATIONS

Locate the two existing book manuscripts and their associated paperback cover documents in the current project workspace or the available project files.

Do not invent book information.

Inspect the actual documents.

The first publication is:

"Secrets of Biblical Signs and Wonders with the Weapons of God"

Author:

Nana Nkwantabisa Affum Djangmah I

The documents include a main manuscript and a separate paperback cover.

The second publication is also supplied as a completed manuscript and paperback cover.

Identify the actual second publication from its supplied documents.

For each publication:

1. Inspect the Word manuscript.
2. Identify its title and author.
3. Identify front matter.
4. Identify the table of contents.
5. Identify chapters and subheadings.
6. Identify paragraphs and special formatting.
7. Identify embedded photographs and illustrations.
8. Identify image captions.
9. Identify tables and quotations.
10. Identify full-page images.
11. Inspect page breaks and section breaks.
12. Inspect the paperback cover document.
13. Identify the front-cover artwork.
14. Identify back-cover description and author biography, where supplied.

Do not assume that every image is an ordinary inline image.

Word documents can contain anchored images, floating objects, text boxes and other complex layouts.

Preserve the relationship between pictures, captions and surrounding text wherever possible.

Do not silently discard unsupported content.

Create a report identifying any content that cannot be converted reliably.

## 4.1 Preserve original manuscripts

The original Word documents must remain unchanged.

Treat them as source documents.

The application must consume approved digital editions rather than depend on Word files at runtime.

Do not bundle original Word manuscripts inside the production application unless there is a specific, justified requirement.

Maintain source materials separately from the application assets.

---

# 5. DIGITAL BOOK FORMATS AND READING ENGINE

The reading engine must support TWO reading modes.

## 5.1 Reflowable reading

Use EPUB 3 as the primary reflowable publication format.

The reading experience must support:

- Adjustable font size.
- Adjustable font family.
- Adjustable line spacing.
- Adjustable paragraph spacing.
- Adjustable reading margins.
- Light theme.
- Dark theme.
- Sepia theme.
- Chapter navigation.
- Table of contents.
- Search within the book.
- Text selection where supported.
- Bookmarks.
- Highlights.
- Personal notes.
- Embedded images.
- Image captions.
- Full-width images.
- Portrait images.
- Landscape images.
- Full-screen image viewing.
- Image zoom.
- Reading progress.

Text must adapt to the available screen size.

Pictures must preserve their aspect ratios and scale appropriately.

Captions must remain associated with their images.

The reader must not unnecessarily load every chapter and every image into memory.

Use appropriate lazy loading, caching and resource management.

## 5.2 Fixed-page reading

Use PDF as the initial fixed-page format.

The PDF reader must preserve the original page composition.

Support:

- Page navigation.
- Previous and next page.
- Page number display.
- Zoom.
- Fit-to-width.
- Fit-to-page.
- Full-screen reading.
- Text search, where supported.
- Image preservation.
- Portrait and landscape pages.
- Responsive viewing on mobile and desktop.

Fixed-page reading must not distort the original document proportions.

## 5.3 Reading-mode selection

Support:

- Automatic reading-mode selection.
- Manual reading-mode selection.

Each book should declare its preferred reading mode and available formats.

Automatic selection should consider the book's available editions and preferred reading mode.

Do not force a reader into a format that the book does not support.

For example:

- A book with only EPUB should open in reflowable mode.
- A book with only PDF should open in fixed-page mode.
- A book with both editions should open using its preferred mode.

The reader must be able to switch modes when both editions are available.

Remember the reader's manual mode preference for that book.

Where possible, preserve the reading location when switching between editions.

Do not assume that an EPUB position and PDF page number correspond directly. Implement a reliable mapping where the publication provides one. Otherwise, use a sensible fallback and explain the limitation to the reader.

## 5.4 Rendering technology evaluation

Before selecting the final EPUB and PDF packages, evaluate suitable Flutter-compatible libraries.

Assess:

- Android support.
- iOS support.
- Windows support.
- macOS support.
- EPUB 3 compatibility.
- Image rendering.
- Navigation.
- Text selection.
- Search.
- Annotation possibilities.
- Performance.
- Maintenance status.
- Licence compatibility.
- Platform-specific limitations.

Do not choose a library solely because it is popular.

Create a documented package evaluation and explain the final choices.

Avoid building a custom EPUB renderer from scratch unless existing solutions cannot satisfy essential requirements.

Keep reading-format implementations behind appropriate interfaces so that a renderer can be replaced without rewriting the entire application.

---

# 6. IMAGE SUPPORT

Images are an essential part of the publications.

The application must support all of the following arrangements:

1. Pictures inserted between paragraphs.
2. Full-page pictures with text on separate pages.
3. Pictures positioned beside or around text.
4. Pictures integrated with text where the original layout matters.
5. Image captions.
6. Illustrations and diagrams.
7. Portrait and landscape images.

The importer must preserve image order and placement wherever possible.

The reader must provide:

- Correct aspect ratio.
- Responsive image scaling.
- Full-screen viewing.
- Zoom.
- Efficient image loading.
- Appropriate image caching.
- Offline image availability.

Do not use low-resolution thumbnails as full-size reading images.

Generate appropriate image variants where necessary.

For images with captions, keep the caption associated with the correct image.

Where image descriptions or alternative text are available, preserve them for accessibility.

Do not silently omit images that cannot be converted.

The conversion report must identify them.

---

# 7. BOOK CONTENT CONVERSION

Build a reliable content-preparation workflow for converting the two Word manuscripts into the digital formats used by the application.

This is an internal development/publishing process.

It is NOT a publisher dashboard or a reader-facing book upload feature.

The initial application does not need to convert Word files at runtime.

The conversion process can be performed using suitable external tools or a dedicated development script.

The workflow should:

1. Read the original DOCX.
2. Extract document structure.
3. Extract images.
4. Identify headings.
5. Identify chapters.
6. Preserve paragraphs and formatting.
7. Preserve captions and image relationships.
8. Identify page breaks.
9. Identify special layouts.
10. Generate EPUB 3.
11. Generate fixed-page PDF.
12. Validate the generated files.
13. Produce an import report.
14. Allow visual comparison with the original documents.

IMPORTANT:

Do not assume that converting DOCX directly to EPUB guarantees correct formatting.

Pay particular attention to floating images, text boxes, section breaks, columns and anchored objects.

If the automatic conversion cannot reproduce a layout reliably, flag it for manual correction.

Do not silently substitute, omit or reposition publication content.

The original Word document is the reference source.

The final digital editions must be visually inspected.

---

# 8. APPLICATION NAVIGATION AND SCREENS

Build a clean, modern, minimal and technologically polished interface.

The application should look like a professional digital reading product.

Avoid unnecessary decoration, excessive gradients, overcrowded screens and inconsistent controls.

The interface should prioritise book covers, typography and reading comfort.

Do not spend development time on final brand identity or marketing assets. The application name, logo and final branding will be supplied separately.

Create a temporary neutral application identity that can be replaced easily.

## 8.1 Main application navigation

The application should contain:

1. My Library.
2. Continue Reading.
3. Bookmarks.
4. Reading History.
5. Settings.

For mobile, use an appropriate mobile navigation pattern.

For Windows and macOS, use a responsive desktop layout with a sidebar or suitable navigation panel.

Do not force a mobile layout onto desktop screens.

## 8.2 Library screen

Display:

- Book covers.
- Titles.
- Authors.
- Reading progress.
- Reading status.
- Continue Reading section.
- Recently opened books.
- Search.
- Sorting.
- Categories, where applicable.

Support:

- Grid view.
- List view.
- Responsive layout.

The library must be generated from the registered book catalogue.

Do not hardcode individual book cards.

Reading status should include:

- Not started.
- In progress.
- Completed.

Define a sensible and consistent completion rule.

## 8.3 Book details screen

Display:

- Front cover.
- Book title.
- Subtitle.
- Author.
- Description.
- Publisher, where available.
- Publication information, where available.
- Category.
- Reading progress.
- Available reading formats.
- Start Reading or Continue Reading button.
- Table of contents.

Use the separate front-cover artwork.

Do not display the entire paperback spread as the digital front cover.

## 8.4 Reading screen

Build a professional, distraction-free reader.

Include:

- Book title.
- Chapter title.
- Reading content.
- Chapter navigation.
- Table of contents.
- Search.
- Reading progress.
- Reading settings.
- Bookmark action.
- Highlight action.
- Notes action.
- Reading-mode switch when supported.
- Image viewer.

Mobile controls should be touch-friendly.

Desktop controls should support mouse and keyboard interactions.

Avoid leaving unnecessary toolbars permanently visible if they interfere with reading.

## 8.5 Settings screen

Provide:

- Theme selection.
- Font family.
- Font size.
- Line spacing.
- Paragraph spacing.
- Reading margins.
- Default reading mode.
- Library display preference.
- Application preferences.
- Local data management.

Separate application-wide preferences from book-specific preferences.

For example, a reader may prefer sepia for one book and dark mode for another.

---

# 9. READING TOOLS

## 9.1 Bookmarks

Readers must be able to save a reading position.

Bookmarks must be associated with:

- Book ID.
- Edition.
- Chapter or content section.
- Stable content location.
- Creation date.
- Optional user label.

Do not rely solely on temporary screen coordinates or page numbers for EPUB bookmarks.

Use durable content-location mechanisms supported by the selected renderer.

## 9.2 Highlights

Readers must be able to highlight selected text where the reading renderer supports text selection.

Store:

- Book ID.
- Chapter or section ID.
- Selected text.
- Content anchor.
- Highlight colour.
- Creation date.

Highlights must remain attached to the correct passage when the font size or theme changes.

## 9.3 Notes

Readers must be able to attach personal notes to passages or reading locations.

Support:

- Creating notes.
- Editing notes.
- Deleting notes.
- Viewing notes by book.
- Navigating back to the associated passage.

Notes must be stored locally.

## 9.4 Reading progress

Automatically save the reader's last location.

Save progress when:

- Changing chapters.
- Changing pages.
- Closing a book.
- Moving the application into the background.
- Periodically during reading.

Avoid writing to the database on every tiny scroll event.

Use sensible throttling and persistence strategies.

When a reader reopens a book, restore the last reading position.

---

# 10. SEARCH

Implement offline search.

Support:

- Searching book titles.
- Searching authors.
- Searching individual books.
- Searching chapter titles.
- Searching publication text.
- Searching captions and image descriptions where practical.

Results should display:

- Book title.
- Chapter.
- Matching text preview.
- Relevant location.

Allow the reader to select a result and jump to the passage.

Choose an appropriate local search implementation based on the expected publication size.

Avoid repeatedly searching entire book files on the main UI thread.

---

# 11. LOCAL DATA STORAGE

Use SQLite with Drift for structured reader data.

Use Riverpod for application state management.

Use a suitable local file-management solution for book assets and reader-generated files.

Keep bundled publication files separate from user-generated reading data.

## 11.1 Suggested database entities

Design an appropriate schema including:

- reading_progress
- bookmarks
- highlights
- notes
- reading_preferences
- app_preferences
- reading_history

A local books table is optional if it is not needed for the bundled catalogue.

Avoid unnecessarily duplicating book metadata that already exists in the registered book manifests.

## 11.2 Database requirements

Implement:

- Stable identifiers.
- Foreign-key relationships where appropriate.
- Database versioning.
- Migration support.
- Transactional operations.
- Safe data updates.
- Error handling.
- Efficient indexing.

Do not destroy reader data when the database schema changes.

The database must support future ownership and synchronisation metadata without requiring an account system now.

Do not implement unused account-related tables merely for appearance.

## 11.3 Storage separation

Bundled books are read-only application assets.

Reader data belongs in the platform's appropriate application data directory.

Use platform-compatible storage APIs.

Do not write permanent reader data into temporary directories or the application installation directory.

Updating the application must not accidentally delete user-generated reading data.

---

# 12. FUTURE-READY ARCHITECTURE

The initial application is not a publishing platform.

Nevertheless, the architecture must avoid unnecessary coupling.

Keep these responsibilities logically separate:

- Book catalogue.
- Book content and file access.
- Reading engine.
- Reader activity and preferences.
- Local storage.
- Publishing/content preparation.

The reader should not care whether a book came from:

- The bundled application assets.
- A future downloaded catalogue.
- A future publisher platform.

It should receive a valid book representation and open the available edition.

Use interfaces and repositories where they provide genuine architectural value.

Do not over-engineer Stage 1 with unused abstractions or simulated online services.

The future publisher-facing book-importing system will be developed separately.

---

# 13. RECOMMENDED TECHNOLOGY STACK

Use the following as the preferred baseline, subject to technical evaluation:

- Flutter.
- Dart.
- Riverpod.
- GoRouter.
- SQLite.
- Drift.
- Path Provider.
- EPUB 3 rendering library.
- PDF rendering library.
- Appropriate image-processing tools.
- Flutter unit and widget testing.
- Integration testing.

Before adding packages:

1. Check compatibility with the current Flutter and Dart versions.
2. Check all four target platforms.
3. Check maintenance status.
4. Check licensing.
5. Check whether the package satisfies the required functionality.
6. Avoid adding multiple packages that perform the same job.

Keep dependencies as lean as reasonably possible.

Do not select a package that works on Android but silently lacks essential support on Windows, macOS or iOS.

Document any platform limitations.

---

# 14. RECOMMENDED PROJECT ARCHITECTURE

Use a modular, feature-oriented architecture with clear separation of responsibilities.

A proposed structure:

lib/
  main.dart

  app/
    app.dart
    router/
    theme/
    configuration/

  core/
    constants/
    errors/
    utilities/
    services/

  features/
    library/
      data/
      domain/
      presentation/

    book_details/
      data/
      domain/
      presentation/

    reader/
      data/
      domain/
      presentation/

    bookmarks/
      data/
      domain/
      presentation/

    highlights/
      data/
      domain/
      presentation/

    notes/
      data/
      domain/
      presentation/

    search/
      data/
      domain/
      presentation/

    reading_progress/
      data/
      domain/
      presentation/

    settings/
      data/
      domain/
      presentation/

  infrastructure/
    database/
    storage/
    book_catalogue/
    book_formats/
    platform/

  shared/
    widgets/
    components/
    models/

test/
  unit/
  widget/
  integration/

assets/
  books/
  fonts/
  images/

docs/
  PROJECT_OVERVIEW.md
  SOFTWARE_REQUIREMENTS.md
  ARCHITECTURE.md
  DATABASE_DESIGN.md
  BOOK_CONTENT_SPECIFICATION.md
  READING_ENGINE_SPECIFICATION.md
  UI_UX_SPECIFICATION.md
  DEVELOPMENT_ROADMAP.md
  CODING_STANDARDS.md
  BOOK_IMPORT_WORKFLOW.md

This is a recommended starting structure.

Adjust it where there is a clear technical reason, but document major deviations.

Do not create empty files and folders merely to make the project appear complete.

---

# 15. USER EXPERIENCE AND DESIGN STANDARDS

The application must be modern, minimal, polished and professional.

Prioritise:

- Excellent typography.
- Consistent spacing.
- Clear hierarchy.
- Readable book covers.
- Smooth navigation.
- Fast loading.
- Responsive layouts.
- Accessible controls.
- Proper loading states.
- Helpful error messages.
- Consistent interactions.

Avoid:

- Excessive animations.
- Unnecessary decorative elements.
- Inconsistent button styles.
- Overcrowded toolbars.
- Tiny touch targets.
- Fixed-width layouts that break on different screens.
- Placeholder screens presented as finished features.

Support:

- Light mode.
- Dark mode.
- Sepia reading mode.

Make reading comfort more important than decorative interface elements.

Use adaptive layouts for mobile, tablet and desktop.

---

# 16. PERFORMANCE, RELIABILITY AND SECURITY

The application must:

- Work offline.
- Load books efficiently.
- Avoid loading all book content into memory.
- Optimise image loading.
- Cache appropriately.
- Release unnecessary resources.
- Preserve reader data.
- Handle missing files.
- Handle damaged EPUB/PDF files.
- Handle malformed manifests.
- Handle database errors.
- Display understandable error messages.
- Avoid crashing when a publication is unavailable.

Use appropriate logging for development and diagnostics.

Do not log personal notes or sensitive reader content unnecessarily.

Validate book IDs and paths.

Prevent unsafe file paths and path traversal.

Treat bundled book content as trusted only after validation.

Do not embed passwords, API secrets or unnecessary credentials in the application.

---

# 17. TESTING REQUIREMENTS

Do not consider a feature complete simply because its interface has been created.

Implement and run appropriate tests.

## 17.1 Book catalogue tests

Test:

- Loading the registered catalogue.
- Valid manifests.
- Invalid manifests.
- Missing covers.
- Missing EPUB files.
- Missing PDF files.
- Duplicate book IDs.
- Unsupported reading modes.
- Optional publication formats.
- Adding a third book without changing library implementation.

## 17.2 Reader tests

Test:

- Opening EPUB.
- Opening PDF.
- Chapter navigation.
- Page navigation.
- Reading-mode selection.
- Image rendering.
- Full-screen images.
- Font-size changes.
- Theme changes.
- Search.
- Progress saving.
- Restoring reading position.

## 17.3 Reader data tests

Test:

- Creating bookmarks.
- Editing bookmarks.
- Deleting bookmarks.
- Creating highlights.
- Saving notes.
- Editing notes.
- Deleting notes.
- Restoring preferences.
- Preserving data after application restart.
- Database migrations.

## 17.4 Cross-platform tests

Test on:

- Android.
- iOS.
- Windows.
- macOS.

Where a platform cannot be built or tested in the current development environment, document the exact limitation.

Do not claim a platform is fully supported simply because the shared Dart code compiles.

---

# 18. GIT AND PROJECT DOCUMENTATION

Use Git if the workspace is already a Git repository.

If it is not, recommend initialising Git after inspecting the workspace and checking for existing files that should not be committed.

Do not overwrite or delete existing work.

Maintain:

- A useful README.
- Architecture documentation.
- Setup instructions.
- Dependency documentation.
- Database migration documentation.
- Book registration instructions.
- Testing instructions.
- Build instructions.

Keep the documentation consistent with the actual implementation.

Do not claim that a feature is complete unless it has been implemented and tested.

---

# 19. DEVELOPMENT WORKFLOW: HOW YOU MUST WORK

This section is especially important.

Do not attempt to implement the entire application in one uncontrolled operation.

Work in defined phases.

## PHASE 0: PROJECT INSPECTION AND TECHNICAL AUDIT

Before modifying anything:

1. Inspect the complete VS Code workspace.
2. Identify whether a Flutter project already exists.
3. Inspect pubspec.yaml.
4. Inspect existing source files.
5. Inspect the current architecture.
6. Identify existing dependencies.
7. Identify existing tests.
8. Identify available book manuscripts and cover documents.
9. Identify the actual second book.
10. Inspect the available development environment.
11. Identify existing functionality worth preserving.
12. Identify missing requirements.
13. Identify technical risks.

Do not create a new Flutter project inside an existing Flutter project.

Do not overwrite working files without a clear reason.

After inspection, produce:

- Current project structure.
- Existing implementation summary.
- Book document inventory.
- Dependency assessment.
- Platform readiness assessment.
- Architecture gaps.
- Recommended implementation plan.
- Any questions that genuinely block progress.

Do not guess when information is unavailable.

## PHASE 1: TECHNICAL BLUEPRINT

Prepare or update the project documentation.

Finalise:

- Architecture.
- Folder structure.
- Book manifest specification.
- Book registration mechanism.
- Database design.
- Storage strategy.
- Reading engine strategy.
- Package selection.
- Navigation.
- UI structure.
- Development phases.
- Acceptance criteria.

Before major implementation, explain important architectural decisions.

## PHASE 2: PROJECT FOUNDATION

Implement:

- Flutter application foundation.
- Routing.
- Riverpod setup.
- Theme system.
- Responsive layout foundation.
- Error handling.
- Logging.
- Local database.
- Storage services.

Run Flutter analysis and tests.

## PHASE 3: BOOK CATALOGUE

Implement:

- Book manifest model.
- Book catalogue service.
- Book registration.
- Asset validation.
- Book cover loading.
- Dynamic library data.
- Book package validation script.

Register the two initial books.

Prove that adding a third sample publication can be done without modifying the library implementation.

## PHASE 4: READING ENGINE

Implement the EPUB and PDF reading infrastructure.

Test both actual publications.

Pay particular attention to:

- Image rendering.
- Chapter navigation.
- Fixed-page layout.
- Reflowable typography.
- Text selection.
- Search.
- Reading location.
- Performance.

## PHASE 5: LIBRARY AND BOOK DETAILS

Implement the library, book details, search, sorting and reading navigation.

Use real book information.

## PHASE 6: READER TOOLS

Implement:

- Bookmarks.
- Highlights.
- Notes.
- Reading progress.
- Reading history.
- Preferences.

Test persistence after restarting the application.

## PHASE 7: VISUAL POLISH AND RESPONSIVENESS

Refine:

- Mobile layout.
- Desktop layout.
- Typography.
- Reading controls.
- Accessibility.
- Image viewer.
- Loading and error states.

## PHASE 8: BOOK INTEGRATION AND QUALITY CONTROL

Complete the two actual publications.

Compare the EPUB and PDF editions against their original manuscripts.

Identify and correct:

- Missing images.
- Incorrect image placement.
- Missing chapters.
- Incorrect chapter ordering.
- Formatting problems.
- Incorrect captions.
- Broken navigation.
- Incorrect metadata.

## PHASE 9: RELEASE PREPARATION

Prepare and test:

- Android build.
- Windows build.
- iOS build.
- macOS build.

Document build requirements, platform limitations and release steps.

---

# 20. RULES FOR AI-ASSISTED DEVELOPMENT

Follow these rules throughout the project.

1. Inspect before modifying.
2. Understand before implementing.
3. Do not invent existing project functionality.
4. Do not delete useful code without justification.
5. Do not rewrite working modules unnecessarily.
6. Do not create duplicate services.
7. Do not add unnecessary dependencies.
8. Do not hardcode individual books into UI components.
9. Do not place database operations directly inside UI widgets.
10. Do not mix EPUB and PDF rendering logic into unrelated screens.
11. Do not put all application logic into main.dart.
12. Do not use temporary mock data as the final implementation.
13. Do not report successful tests that were not actually executed.
14. Do not ignore warnings or errors.
15. Do not silently omit unsupported publication content.
16. Do not implement future commercial features in Stage 1.
17. Do not introduce unnecessary backend infrastructure.
18. Do not sacrifice maintainability for speed.
19. Do not make major architectural changes without explaining them.
20. Keep documentation updated as the implementation evolves.

When you encounter an ambiguity:

- Explain the issue.
- Present the recommended solution.
- Explain its consequences.
- Ask only if a decision is genuinely required from me.

Where the decision is a routine technical matter within the agreed architecture, make a sensible professional decision and document it.

Do not repeatedly ask me to approve every minor implementation detail.

---

# 21. DEFINITION OF A SUCCESSFUL STAGE 1 RELEASE

The project is considered complete only when the following are satisfied.

### Application

- Runs on the intended platforms.
- Works without internet.
- Opens directly into the library.
- Does not require user registration.
- Displays the two initial books.

### Book catalogue

- Uses registered book manifests.
- Does not hardcode individual book cards.
- Supports adding further books through the documented process.
- Validates book packages.
- Handles missing or invalid books gracefully.

### Reading engine

- Opens EPUB books.
- Opens fixed-page PDF books.
- Supports both reading modes where available.
- Displays images correctly.
- Supports chapter and page navigation.
- Provides an appropriate reading experience on mobile and desktop.

### Reader tools

- Bookmarks work.
- Highlights work where supported.
- Notes work.
- Reading progress is retained.
- Preferences are retained.
- Search works offline.

### Data

- Reader data persists after restart.
- Application updates do not unnecessarily destroy reader data.
- Database migrations are supported.

### Quality

- No critical known defects.
- No major unhandled errors.
- Important features have tests.
- Both actual publications have been visually inspected.
- Documentation is complete and accurate.

---

# 22. YOUR FIRST RESPONSE AND IMMEDIATE ACTION

Start with PHASE 0 only.

Do not immediately start building the application.

Inspect the actual VS Code workspace and all relevant files.

Then report:

1. What already exists.
2. Whether a Flutter project is already configured.
3. What useful code and dependencies are present.
4. Whether the two book manuscripts and cover documents are available.
5. What their actual structure and content look like.
6. What needs to be preserved.
7. What needs to be added or corrected.
8. What package choices need investigation.
9. Whether the four target platforms are supported by the current environment.
10. Your recommended implementation sequence.

If the workspace contains an existing implementation, work with it rather than starting over.

If the manuscripts are not accessible in the workspace, identify that clearly and request their location. Do not invent or fabricate their contents.

After presenting the audit and proposed plan, proceed with the implementation phases systematically, unless a genuinely important decision requires my input.

For every phase, report:

- What was implemented.
- Which files were created or changed.
- Important technical decisions.
- Tests executed.
- Test results.
- Known limitations.
- Remaining work.
- The next recommended phase.

Always distinguish between implemented, partially implemented and planned functionality.

---

# FINAL PROJECT PRINCIPLE

Build a professional digital reading application, not a basic Word/PDF viewer.

Build a reusable reading engine, not an application hardcoded around two books.

The first two publications are the initial content, not the limit of the platform.

The architecture must make future book additions straightforward, preserve reader data, support illustrated publications and allow later commercial expansion without unnecessarily rebuilding the application.

Prioritise correctness, reading quality, maintainability, performance and a reliable user experience.

Begin by inspecting the existing workspace. Do not start by writing code.