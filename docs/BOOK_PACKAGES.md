# READEN book packages

## Source material and approved editions

Original DOCX manuscripts and paperback-cover documents remain preserved as
publishing source material. They must not be loaded by the application. A
publication becomes readable only after approved EPUB and/or PDF output has
been generated, validated, and visually checked against its DOCX source.

The planned runtime layout is:

```
assets/books/
  catalogue.json
  <stable-book-id>/
    book.json
    cover.jpg
    thumbnail.jpg
    editions/
      reflowable.epub
      fixed-layout.pdf
    images/
```

The `assets/books/` folder and every book directory (including its
`editions/` directory) are explicitly registered in `pubspec.yaml`, so their
contents are bundled by Flutter. Flutter does not recursively bundle child
directories named by a parent asset entry. The registration generator produces
the runtime `catalogue.json`; Flutter cannot reliably discover arbitrary
bundled directories at runtime.

## Manifest contract

Each `book.json` will contain the following required fields:

```json
{
  "id": "stable_lowercase_identifier",
  "title": "Publication title",
  "author": "Author name",
  "description": "Reader-facing description",
  "language": "en",
  "cover": "cover.jpg",
  "thumbnail": "thumbnail.jpg",
  "preferredReadingMode": "reflowable",
  "version": 1,
  "formats": {
    "reflowable": "editions/reflowable.epub",
    "fixedPage": "editions/fixed-layout.pdf"
  }
}
```

`id` is permanent and is the only identity stored in progress, bookmark,
highlight, note, and history records. Titles must never be used as database
identity.

The validation script added in the catalogue phase will reject duplicate IDs,
missing required fields, unsupported paths, missing referenced files, and a
manifest with no reading format.

## Adding a future book

1. Preserve source files outside of the runtime book package.
2. Produce and manually approve EPUB/PDF editions.
3. Add the book folder and manifest using a new stable ID, then register its
   directory and `editions/` directory in `pubspec.yaml`.
4. Run `flutter pub get`, then `dart run tool/register_books.dart` to validate every package and
   generate `catalogue.json`; use `--check` in CI.
5. Run tests and build the target applications.

No reader, library, or database code should change for a normal book addition.

## Current conversion staging

Generated material is kept under the ignored `staging/` directory and is never
loaded by READEN. On 5 December 2026, read-only Microsoft Word exports produced
these *unapproved* PDF candidates from the supplied source documents:

- `secrets-of-biblical-signs-and-wonders/manuscript.pdf` — 208 pages;
- `secrets-of-biblical-signs-and-wonders/full-edition-candidate.pdf` — 210
  pages after assembling the supplied cover and manuscript in memory;
- `the-messenger/manuscript.pdf` — 83 pages.

The files have valid `%PDF-1.7` headers. Page counts are a structural check,
not publication approval. The owner must visually compare each candidate with
its DOCX source, confirm cover sequencing and image fidelity, then explicitly
promote a chosen edition into `assets/books/<id>/editions/`.

### EPUB candidate workflow

The selected Stage 1 reading format is reflowable EPUB. Microsoft Word desktop
does not provide a supported EPUB export in this environment, so READEN uses a
reproducible local preparation route:

1. Open each source DOCX read-only in Word and export *filtered HTML* into
   `staging/docx-html/`. This preserves the manuscript text and Word-exported
   illustration files.
2. Run `python -m pip install -r tool/book_builder_requirements.txt` once, then
   run `tool/build_epub_from_word_html.py` with the HTML source, stable book ID,
   title, and author. The tool packages EPUB 3 navigation, XHTML, CSS, and the
   referenced images and validates the resulting ZIP/XML structure.
3. Open the candidate in READEN's renderer spike and at least one independent
   EPUB reader. Review headings, chapter navigation, illustrations, captions,
   links, and text flow against the DOCX source.
4. Only after that review, copy the approved EPUB and approved cover assets to
   `assets/books/<id>/`, write `book.json`, and run the catalogue generator.

On 6 December 2026, the following unapproved EPUB candidates were generated
and structurally validated in `staging/epub-candidates/`:

- `secrets-of-biblical-signs-and-wonders.epub` — 5.24 MB;
- `the-messenger.epub` — 3.20 MB.

They are deliberately excluded from Flutter assets until visual publication
approval is recorded.
