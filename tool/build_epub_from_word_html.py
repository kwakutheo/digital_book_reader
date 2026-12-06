#!/usr/bin/env python3
"""Build a reviewable EPUB 3 candidate from Microsoft Word filtered HTML.

The application never reads DOCX files directly. This tool is intentionally a
publication-preparation tool: output should be visually reviewed before it is
copied to assets/books/<id>/editions/.

Install the one tool dependency with:
  python -m pip install -r tool/book_builder_requirements.txt
"""

from __future__ import annotations

import argparse
import hashlib
import html
import mimetypes
import re
import shutil
import sys
import tempfile
import uuid
import zipfile
from pathlib import Path, PurePosixPath
from xml.etree import ElementTree as etree

try:
    from bs4 import BeautifulSoup, Comment
except ImportError as error:
    raise SystemExit(
        'Missing Beautiful Soup. Run: '
        'python -m pip install -r tool/book_builder_requirements.txt'
    ) from error


_BOOK_ID = re.compile(r'^[a-z0-9][a-z0-9_-]*$')
_VOID_ELEMENTS = {'area', 'base', 'br', 'col', 'embed', 'hr', 'img', 'input', 'link', 'meta', 'param', 'source', 'track', 'wbr'}
_UNSAFE_ELEMENTS = {'script', 'iframe', 'object', 'embed', 'applet', 'form', 'input', 'button', 'select', 'textarea'}
_WORD_ONLY_PREFIXES = ('o:', 'v:', 'w:', 'm:')


def parse_arguments() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--input-html', required=True, type=Path)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--book-id', required=True)
    parser.add_argument('--title', required=True)
    parser.add_argument('--author', required=True)
    parser.add_argument('--language', default='en')
    return parser.parse_args()


def _text(value: object) -> str:
    return str(value).strip()


def clean_word_html(source: Path) -> tuple[str, list[tuple[str, str]]]:
    soup = BeautifulSoup(source.read_text(encoding='utf-8', errors='replace'), 'html.parser')
    for comment in soup.find_all(string=lambda value: isinstance(value, Comment)):
        comment.extract()
    for element in list(soup.find_all(True)):
        name = element.name.lower()
        if name in _UNSAFE_ELEMENTS or name.startswith(_WORD_ONLY_PREFIXES):
            element.decompose()
            continue
        if name == 'style':
            element.extract()
            continue
        for attribute in list(element.attrs):
            lower = attribute.lower()
            if lower.startswith('on') or lower in {'xmlns', 'lang', 'language'}:
                del element.attrs[attribute]
    body = soup.body or soup
    for image in body.find_all('img'):
        source_name = _text(image.get('src', '')).replace('\\', '/')
        image['src'] = f'images/{PurePosixPath(source_name).name}'
        image['alt'] = _text(image.get('alt', '')) or 'Publication illustration'

    navigation: list[tuple[str, str]] = []
    seen_ids: set[str] = set()
    for number, heading in enumerate(body.find_all(['h1', 'h2', 'h3']), start=1):
        label = ' '.join(heading.get_text(' ', strip=True).split())
        if not label:
            continue
        base = re.sub(r'[^a-z0-9]+', '-', label.lower()).strip('-') or 'section'
        identifier = base
        suffix = 2
        while identifier in seen_ids:
            identifier = f'{base}-{suffix}'
            suffix += 1
        seen_ids.add(identifier)
        heading['id'] = identifier
        navigation.append((label, identifier))

    # XHTML accepts only its five predefined named entities.  ``minimal``
    # writes Word's typographic entities as UTF-8 characters instead.
    content = body.decode_contents(formatter='minimal')
    return content, navigation


def write_text(path: Path, value: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(value, encoding='utf-8', newline='\n')


def build_epub(arguments: argparse.Namespace) -> Path:
    if not _BOOK_ID.fullmatch(arguments.book_id):
        raise ValueError('--book-id must be a stable lowercase identifier.')
    source = arguments.input_html.resolve()
    if not source.is_file():
        raise FileNotFoundError(f'Missing HTML export: {source}')
    assets = source.parent / f'{source.stem}_files'
    if not assets.is_dir():
        raise FileNotFoundError(f'Missing Word image folder: {assets}')

    content, navigation = clean_word_html(source)
    build_id = uuid.uuid5(uuid.NAMESPACE_URL, f'readen:{arguments.book_id}:1')
    stylesheet = '''body { font-family: serif; line-height: 1.55; margin: 0 0.75rem; }
h1, h2, h3 { break-after: avoid; margin-top: 1.7em; }
p { margin: 0 0 0.8em; text-align: justify; }
img { display: block; height: auto; margin: 1em auto; max-width: 100%; }
a { color: inherit; }
'''
    xhtml = f'''<?xml version="1.0" encoding="utf-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" xml:lang="{html.escape(arguments.language)}" lang="{html.escape(arguments.language)}">
<head><title>{html.escape(arguments.title)}</title><link rel="stylesheet" type="text/css" href="styles.css" /></head>
<body>{content}</body>
</html>
'''
    nav_items = ''.join(
        f'<li><a href="content.xhtml#{html.escape(identifier)}">{html.escape(label)}</a></li>'
        for label, identifier in navigation
    ) or '<li><a href="content.xhtml">Start reading</a></li>'
    nav = f'''<?xml version="1.0" encoding="utf-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" xml:lang="{html.escape(arguments.language)}">
<head><title>Contents</title></head>
<body><nav epub:type="toc" id="toc" xmlns:epub="http://www.idpf.org/2007/ops"><h1>Contents</h1><ol>{nav_items}</ol></nav></body>
</html>
'''
    with tempfile.TemporaryDirectory(prefix='readen-epub-') as temporary:
        root = Path(temporary)
        oebps = root / 'OEBPS'
        write_text(root / 'mimetype', 'application/epub+zip')
        write_text(root / 'META-INF' / 'container.xml', '''<?xml version="1.0"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container"><rootfiles><rootfile full-path="OEBPS/package.opf" media-type="application/oebps-package+xml"/></rootfiles></container>
''')
        write_text(oebps / 'content.xhtml', xhtml)
        write_text(oebps / 'nav.xhtml', nav)
        write_text(oebps / 'styles.css', stylesheet)
        images: list[tuple[str, str]] = []
        for image in sorted(assets.iterdir()):
            if not image.is_file() or image.suffix.lower() not in {'.jpg', '.jpeg', '.gif', '.png', '.svg'}:
                continue
            destination = oebps / 'images' / image.name
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(image, destination)
            media_type = mimetypes.guess_type(image.name)[0] or 'application/octet-stream'
            images.append((image.name, media_type))
        image_manifest = ''.join(
            f'<item id="image-{index}" href="images/{html.escape(name)}" media-type="{media_type}"/>'
            for index, (name, media_type) in enumerate(images, start=1)
        )
        digest = hashlib.sha256(source.read_bytes()).hexdigest()
        package = f'''<?xml version="1.0" encoding="utf-8"?>
<package xmlns="http://www.idpf.org/2007/opf" unique-identifier="publication-id" version="3.0" xml:lang="{html.escape(arguments.language)}">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:identifier id="publication-id">urn:uuid:{build_id}</dc:identifier><dc:title>{html.escape(arguments.title)}</dc:title><dc:creator>{html.escape(arguments.author)}</dc:creator><dc:language>{html.escape(arguments.language)}</dc:language><meta property="dcterms:modified">2026-12-06T00:00:00Z</meta><meta name="readen:source-sha256" content="{digest}"/></metadata>
  <manifest><item id="content" href="content.xhtml" media-type="application/xhtml+xml"/><item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/><item id="styles" href="styles.css" media-type="text/css"/>{image_manifest}</manifest>
  <spine><itemref idref="content"/></spine>
</package>
'''
        write_text(oebps / 'package.opf', package)
        output = arguments.output.resolve()
        output.parent.mkdir(parents=True, exist_ok=True)
        with zipfile.ZipFile(output, 'w') as archive:
            archive.write(root / 'mimetype', 'mimetype', compress_type=zipfile.ZIP_STORED)
            for file in sorted(root.rglob('*')):
                if file.is_file() and file.name != 'mimetype':
                    archive.write(file, file.relative_to(root).as_posix(), compress_type=zipfile.ZIP_DEFLATED)
    return arguments.output.resolve()


def validate_epub(path: Path) -> None:
    with zipfile.ZipFile(path) as archive:
        files = archive.namelist()
        if not files or files[0] != 'mimetype' or archive.read('mimetype') != b'application/epub+zip':
            raise ValueError('EPUB must begin with an uncompressed mimetype entry.')
        required = {'META-INF/container.xml', 'OEBPS/package.opf', 'OEBPS/content.xhtml', 'OEBPS/nav.xhtml'}
        missing = required.difference(files)
        if missing:
            raise ValueError(f'EPUB is missing required entries: {sorted(missing)}')
        etree.fromstring(archive.read('OEBPS/package.opf'))
        etree.fromstring(archive.read('OEBPS/content.xhtml'))
        etree.fromstring(archive.read('OEBPS/nav.xhtml'))


def main() -> int:
    arguments = parse_arguments()
    output = build_epub(arguments)
    validate_epub(output)
    print(f'Built and structurally validated EPUB: {output}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
