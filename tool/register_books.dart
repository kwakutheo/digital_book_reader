import 'dart:convert';
import 'dart:io';

const _booksDirectory = 'assets/books';
const _catalogueFile = 'assets/books/catalogue.json';

Future<void> main(List<String> arguments) async {
  final checkOnly = arguments.contains('--check');
  if (arguments.any((argument) => argument != '--check')) {
    throw ArgumentError('Usage: dart run tool/register_books.dart [--check]');
  }

  final root = Directory.current;
  final booksDirectory = Directory(
    '${root.path}${Platform.pathSeparator}$_booksDirectory',
  );
  if (!await booksDirectory.exists()) {
    throw StateError('Missing required directory: $_booksDirectory');
  }

  final bookDirectories = await booksDirectory
      .list(followLinks: false)
      .where((entry) => entry is Directory)
      .cast<Directory>()
      .toList();
  bookDirectories.sort((first, second) => first.path.compareTo(second.path));

  final identifiers = <String>{};
  final paths = <String>[];
  for (final directory in bookDirectories) {
    final manifest = File(
      '${directory.path}${Platform.pathSeparator}book.json',
    );
    if (!await manifest.exists()) {
      throw StateError(
        'Book directory ${directory.path} is missing book.json.',
      );
    }

    final json = await _readObject(manifest);
    final id = _requiredBookId(json, manifest.path);
    final directoryName = directory.uri.pathSegments
        .where((segment) => segment.isNotEmpty)
        .last;
    if (id != directoryName) {
      throw StateError(
        'Book id "$id" must exactly match its directory "$directoryName".',
      );
    }
    if (!identifiers.add(id)) {
      throw StateError('Duplicate book id "$id".');
    }

    await _validateManifest(json, directory, manifest.path);
    paths.add('$_booksDirectory/$id/book.json');
  }

  final encoded = const JsonEncoder.withIndent(
    '  ',
  ).convert({'version': 1, 'books': paths});
  final catalogue = File(
    '${root.path}${Platform.pathSeparator}$_catalogueFile',
  );
  final expected = '$encoded\n';
  final current = await catalogue.exists()
      ? await catalogue.readAsString()
      : null;

  if (checkOnly) {
    if (current != expected) {
      throw StateError(
        '$_catalogueFile is outdated. Run dart run tool/register_books.dart.',
      );
    }
    stdout.writeln(
      'Validated ${paths.length} book package(s); catalogue is current.',
    );
    return;
  }

  if (current != expected) {
    await catalogue.writeAsString(expected);
  }
  stdout.writeln(
    'Validated ${paths.length} book package(s) and wrote $_catalogueFile.',
  );
}

Future<void> _validateManifest(
  Map<String, Object?> json,
  Directory directory,
  String manifestPath,
) async {
  for (final field in [
    'title',
    'author',
    'description',
    'language',
    'cover',
    'thumbnail',
    'preferredReadingMode',
  ]) {
    _requiredString(json, field, manifestPath);
  }

  final version = json['version'];
  if (version is! int || version < 1) {
    throw StateError(
      '$manifestPath field "version" must be a positive integer.',
    );
  }

  final mode = _requiredString(json, 'preferredReadingMode', manifestPath);
  if (mode != 'reflowable' && mode != 'fixedPage') {
    throw StateError(
      '$manifestPath has unsupported preferredReadingMode "$mode".',
    );
  }

  final formats = json['formats'];
  if (formats is! Map<String, Object?>) {
    throw StateError('$manifestPath field "formats" must be an object.');
  }
  final reflowable = formats['reflowable'];
  final fixedPage = formats['fixedPage'];
  if (reflowable is! String && fixedPage is! String) {
    throw StateError('$manifestPath must declare an EPUB and/or PDF format.');
  }
  if (reflowable is String) {
    await _validateFilePath(directory, reflowable, manifestPath);
  }
  if (fixedPage is String) {
    await _validateFilePath(directory, fixedPage, manifestPath);
  }

  await _validateFilePath(
    directory,
    _requiredString(json, 'cover', manifestPath),
    manifestPath,
  );
  await _validateFilePath(
    directory,
    _requiredString(json, 'thumbnail', manifestPath),
    manifestPath,
  );
}

Future<void> _validateFilePath(
  Directory bookDirectory,
  String relativePath,
  String manifestPath,
) async {
  final segments = relativePath.split('/');
  if (relativePath.isEmpty ||
      relativePath.startsWith('/') ||
      relativePath.startsWith('\\') ||
      relativePath.contains('\\') ||
      relativePath.contains(':') ||
      segments.any(
        (segment) => segment.isEmpty || segment == '.' || segment == '..',
      )) {
    throw StateError('$manifestPath has an unsafe path "$relativePath".');
  }

  final file = File(
    '${bookDirectory.path}${Platform.pathSeparator}$relativePath',
  );
  if (!await file.exists()) {
    throw StateError('$manifestPath references a missing file: $relativePath');
  }
}

Future<Map<String, Object?>> _readObject(File file) async {
  final decoded = jsonDecode(await file.readAsString());
  if (decoded is! Map<String, Object?>) {
    throw StateError('${file.path} must contain a JSON object.');
  }
  return decoded;
}

String _requiredString(Map<String, Object?> json, String field, String source) {
  final value = json[field];
  if (value is String && value.trim().isNotEmpty) {
    return value;
  }
  throw StateError('$source field "$field" must be a non-empty string.');
}

String _requiredBookId(Map<String, Object?> json, String source) {
  final value = _requiredString(json, 'id', source);
  if (!RegExp(r'^[a-z0-9][a-z0-9_-]*$').hasMatch(value)) {
    throw StateError(
      '$source field "id" must be a stable lowercase identifier.',
    );
  }
  return value;
}
