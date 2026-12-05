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

The `assets/books/` folder is explicitly registered in `pubspec.yaml`, so its
contents are bundled by Flutter. The registration generator produces the
runtime `catalogue.json`; Flutter cannot reliably discover arbitrary bundled
directories at runtime.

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
3. Add the book folder and manifest using a new stable ID.
4. Run `dart run tool/register_books.dart` to validate every package and
   generate `catalogue.json`; use `--check` in CI.
5. Run tests and build the target applications.

No reader, library, or database code should change for a normal book addition.
