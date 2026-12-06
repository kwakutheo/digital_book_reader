enum ReadingMode {
  reflowable('reflowable'),
  fixedPage('fixedPage');

  const ReadingMode(this.wireValue);

  final String wireValue;

  static ReadingMode fromWireValue(String value) {
    return ReadingMode.values.firstWhere(
      (mode) => mode.wireValue == value,
      orElse: () =>
          throw FormatException('Unsupported preferredReadingMode "$value".'),
    );
  }
}

class BookFormats {
  const BookFormats({this.reflowable, this.fixedPage});

  final String? reflowable;
  final String? fixedPage;

  bool get hasReadableEdition => reflowable != null || fixedPage != null;
  bool get hasBothFormats => reflowable != null && fixedPage != null;

  factory BookFormats.fromJson(Map<String, Object?> json) {
    return BookFormats(
      reflowable: _optionalAssetPath(json, 'reflowable'),
      fixedPage: _optionalAssetPath(json, 'fixedPage'),
    );
  }
}

class BookChapter {
  const BookChapter({required this.id, required this.title, this.locator});

  final String id;
  final String title;
  final String? locator;

  factory BookChapter.fromJson(Map<String, Object?> json) {
    return BookChapter(
      id: _requiredString(json, 'id'),
      title: _requiredString(json, 'title'),
      locator: json['locator'] as String?,
    );
  }
}

class BookManifest {
  const BookManifest({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.language,
    required this.cover,
    required this.thumbnail,
    required this.preferredReadingMode,
    required this.version,
    required this.formats,
    this.subtitle,
    this.publisher,
    this.category,
    this.publicationDate,
    this.isbn,
    this.chapters = const [],
  });

  final String id;
  final String title;
  final String author;
  final String description;
  final String language;
  final String cover;
  final String thumbnail;
  final ReadingMode preferredReadingMode;
  final int version;
  final BookFormats formats;
  final String? subtitle;
  final String? publisher;
  final String? category;
  final String? publicationDate;
  final String? isbn;
  final List<BookChapter> chapters;

  factory BookManifest.fromJson(Map<String, Object?> json) {
    final formatsValue = json['formats'];
    if (formatsValue is! Map<String, Object?>) {
      throw const FormatException(
        'Book manifest field "formats" must be an object.',
      );
    }

    final chaptersValue = json['chapters'];
    final chapters = switch (chaptersValue) {
      null => const <Object?>[],
      List<Object?>() => chaptersValue,
      _ => throw const FormatException(
        'Book manifest field "chapters" must be a list.',
      ),
    };
    final formats = BookFormats.fromJson(formatsValue);
    if (!formats.hasReadableEdition) {
      throw const FormatException(
        'Book manifest must declare at least one reading format.',
      );
    }

    return BookManifest(
      id: _requiredBookId(json),
      title: _requiredString(json, 'title'),
      author: _requiredString(json, 'author'),
      description: _requiredString(json, 'description'),
      language: _requiredString(json, 'language'),
      cover: _requiredAssetPath(json, 'cover'),
      thumbnail: _requiredAssetPath(json, 'thumbnail'),
      preferredReadingMode: ReadingMode.fromWireValue(
        _requiredString(json, 'preferredReadingMode'),
      ),
      version: _requiredInt(json, 'version'),
      formats: formats,
      subtitle: json['subtitle'] as String?,
      publisher: json['publisher'] as String?,
      category: json['category'] as String?,
      publicationDate: json['publicationDate'] as String?,
      isbn: json['isbn'] as String?,
      chapters: [
        for (final chapter in chapters)
          if (chapter is Map<String, Object?>)
            BookChapter.fromJson(chapter)
          else
            throw const FormatException(
              'Every book manifest chapter must be an object.',
            ),
      ],
    );
  }
}

String _requiredString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is String && value.trim().isNotEmpty) {
    return value;
  }
  throw FormatException(
    'Book manifest field "$key" must be a non-empty string.',
  );
}

String _requiredBookId(Map<String, Object?> json) {
  final value = _requiredString(json, 'id');
  if (!RegExp(r'^[a-z0-9][a-z0-9_-]*$').hasMatch(value)) {
    throw const FormatException(
      'Book manifest field "id" must be a stable lowercase identifier.',
    );
  }
  return value;
}

int _requiredInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int && value > 0) {
    return value;
  }
  throw FormatException(
    'Book manifest field "$key" must be a positive integer.',
  );
}

String _requiredAssetPath(Map<String, Object?> json, String key) {
  final value = _requiredString(json, key);
  _validateRelativeAssetPath(value, key);
  return value;
}

String? _optionalAssetPath(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) {
    return null;
  }
  if (value is! String || value.trim().isEmpty) {
    throw FormatException(
      'Book manifest field "$key" must be a non-empty string when present.',
    );
  }
  _validateRelativeAssetPath(value, key);
  return value;
}

void _validateRelativeAssetPath(String value, String key) {
  final segments = value.split('/');
  if (value.startsWith('/') ||
      value.startsWith('\\') ||
      value.contains('\\') ||
      value.contains(':') ||
      segments.any(
        (segment) => segment.isEmpty || segment == '.' || segment == '..',
      )) {
    throw FormatException(
      'Book manifest field "$key" must be a safe relative asset path.',
    );
  }
}
