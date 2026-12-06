# Reading-renderer evaluation

Evaluation date: 5 December 2026. The required release targets are Android,
iOS, Windows, and macOS. READEN is offline-first, so both renderers must load
bundled assets or local files without a network dependency.

## PDF candidates

| Candidate | Target coverage | Required reader capabilities | Licence / delivery risk | Decision |
| --- | --- | --- | --- | --- |
| [Syncfusion Flutter PDF Viewer](https://pub.dev/packages/syncfusion_flutter_pdfviewer) | Android, iOS, Windows, macOS | Documented zoom, lazy page rendering, page navigation, text selection/search, document bookmarks, and text markup annotations | Commercial licence or qualifying Community licence required | Preferred functional candidate, pending licence confirmation and version spike |
| [pdfrx](https://pub.dev/packages/pdfrx) | Android, iOS, Windows, macOS | Asset/local document viewing, PDFium rendering, page-level API | MIT, but current 3.2 requires Flutter 3.50/Dart 3.14+; READEN currently runs Dart 3.11.4 | Re-evaluate after a deliberate Flutter/Dart upgrade |
| `flutter_pdfview` | Android, iOS only | Does not meet desktop requirement | MIT | Rejected |

**Current PDF decision:** do not add a runtime PDF dependency until the owner
confirms a Syncfusion commercial/community licence, or the Flutter SDK is
upgraded and `pdfrx` passes a real-publication spike. The PDF renderer will
remain behind READEN's fixed-page reader interface.

## EPUB candidates

| Candidate | Target coverage | Required reader capabilities | Delivery risk | Decision |
| --- | --- | --- | --- | --- |
| [flutter_epub_viewer](https://pub.dev/packages/flutter_epub_viewer) | Android, iOS, macOS, web | EPUB.js paging, search, highlights, themes, and stored locations | No Windows support | Rejected for READEN Stage 1 |
| [epub_view](https://pub.dev/packages/epub_view) | pub.dev lists all targets, but its package description names web/macOS/Android/iOS | Flutter-native rendering based on `epubx` | EPUB 3 CSS fidelity, Windows behaviour, search, and stable annotation anchors must be proven with the actual books | Candidate only for a controlled spike; not selected |
| [epubx](https://pub.dev/packages/epubx) | Pure Dart | Parsing only | Would require READEN to build its own EPUB layout, selection, and annotation renderer | Not appropriate as the primary Stage 1 renderer |
| Vendored EPUB.js via [flutter_inappwebview](https://pub.dev/packages/flutter_inappwebview) | Android, iOS, Windows, macOS | Standards-oriented browser layout, JavaScript bridge for locations, selections, search, and annotations | Apache-2.0 plugin; integration work is required; Windows requires NuGet CLI and target builds must prove local asset access | Selected for the EPUB technical spike |

**Current EPUB decision:** READEN will use a small adapter around a vendored,
pinned EPUB.js distribution in `flutter_inappwebview` 6.1.5. This is not a
custom EPUB layout engine: EPUB.js retains format rendering responsibility,
while READEN owns its UI, storage, durable locators, and accessibility
validation. The Windows build remains conditional on NuGet CLI availability;
mobile and macOS target builds must still prove local asset access.

## Required acceptance spike

Before choosing a production dependency, test each candidate against both
approved editions on Windows and one mobile target. The spike must verify:

1. bundled/offline load, chapter navigation, and a table of contents;
2. portrait and landscape image fidelity, captions, and full-screen image
   viewing;
3. text selection, search, durable location restoration, and highlight/note
   anchors after a font/theme change;
4. PDF zoom, page navigation, search, selection, and fit modes;
5. memory behaviour when chapters/pages are not visible;
6. platform build and licence compliance.

No renderer may be marked supported merely because shared Dart code compiles.
The final package decision and limitations will be recorded after those
acceptance tests.
