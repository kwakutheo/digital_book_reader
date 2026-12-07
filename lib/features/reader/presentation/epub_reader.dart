import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../settings/domain/reader_display_preferences.dart';
import '../data/reader_activity_coordinator.dart';
import '../domain/reader_location.dart';
import '../domain/reader_session.dart';

/// A self-contained, offline EPUB.js reading surface.
///
/// The HTML shell and EPUB.js are served through a private `readen://` scheme.
/// The selected EPUB is streamed through that same scheme, so the WebView does
/// not need to receive a multi-megabyte book through its JavaScript bridge.
class EpubReader extends StatefulWidget {
  const EpubReader({
    required this.session,
    required this.activityCoordinator,
    required this.displayPreferences,
    required this.onClose,
    super.key,
  });

  final ReaderSession session;
  final ReaderActivityCoordinator activityCoordinator;
  final ReaderDisplayPreferences displayPreferences;
  final VoidCallback onClose;

  @override
  State<EpubReader> createState() => _EpubReaderState();
}

class _EpubReaderState extends State<EpubReader> {
  static const _readerHtmlAsset = 'assets/reader_engine/reader.html';
  static const _epubJsAsset = 'assets/reader_engine/epubjs/epub.min.js';
  static const _jsZipAsset = 'assets/reader_engine/epubjs/jszip.min.js';

  late final ReaderSessionHandle _sessionHandle;
  late final Future<void> _preparation;

  InAppWebViewController? _controller;
  ReaderLocation? _location;
  String? _restoredLocator;
  String? _readerHtmlContents;
  String? _errorMessage;
  bool _documentLoaded = false;
  bool _bookOpened = false;
  bool _readerReady = false;
  bool _closing = false;
  bool _bookmarkSaving = false;

  @override
  void initState() {
    super.initState();
    final openedAt = DateTime.now();
    _sessionHandle = ReaderSessionHandle(
      id: '${widget.session.bookId}-${openedAt.microsecondsSinceEpoch}',
      openedAt: openedAt,
    );
    _preparation = _prepareReadingSession();
    unawaited(_loadReaderHtml());
  }

  Future<void> _prepareReadingSession() async {
    try {
      final restored = await widget.activityCoordinator.restoreLocation(
        widget.session,
      );
      _location = restored ?? _initialLocation;
      _restoredLocator = restored?.locator;
      await widget.activityCoordinator.begin(
        widget.session,
        _sessionHandle,
        restoredLocation: restored,
      );
    } catch (_) {
      // The reader remains usable even if local activity persistence is
      // temporarily unavailable. The next location event will retry saving.
      _location ??= _initialLocation;
    }
  }

  ReaderLocation get _initialLocation => const ReaderLocation(
    locator: 'epubcfi(/6/2!)',
    progress: 0,
    displayLocation: 'Start',
  );

  Future<void> _loadReaderHtml() async {
    try {
      final html = await rootBundle.loadString(_readerHtmlAsset);
      if (!mounted) {
        return;
      }
      setState(() => _readerHtmlContents = html);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'The offline reading surface could not be loaded.';
      });
    }
  }

  Future<void> _openBookIfReady() async {
    if (_bookOpened ||
        !_documentLoaded ||
        _controller == null ||
        _readerHtmlContents == null) {
      return;
    }
    _bookOpened = true;
    try {
      await _preparation;
      final controller = _controller;
      if (!mounted || controller == null) {
        _bookOpened = false;
        return;
      }
      final display = _displayValues(widget.displayPreferences, context);
      final assetUrl =
          'readen://reader/book/${Uri.encodeComponent(widget.session.assetPath)}';
      await controller.evaluateJavascript(
        source:
            'window.readenOpen('
            '${jsonEncode(assetUrl)}, '
            '${jsonEncode(_restoredLocator)}, '
            '${jsonEncode(display)}'
            ');',
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      _bookOpened = false;
      setState(() {
        _errorMessage = 'READEN could not start this EPUB.';
      });
    }
  }

  Future<CustomSchemeResponse?> _loadCustomResource(
    WebResourceRequest request,
  ) async {
    try {
      final url = Uri.parse(request.url.toString());
      if (url.scheme != 'readen' || url.host != 'reader') {
        return null;
      }
      if (url.path == '/engine/epub.min.js') {
        return _assetResponse(_epubJsAsset, 'application/javascript');
      }
      if (url.path == '/engine/jszip.min.js') {
        return _assetResponse(_jsZipAsset, 'application/javascript');
      }
      const bookPathPrefix = '/book/';
      if (url.path.startsWith(bookPathPrefix)) {
        final requestedAsset = Uri.decodeComponent(
          url.path.substring(bookPathPrefix.length),
        );
        if (requestedAsset == widget.session.assetPath) {
          return _assetResponse(
            requestedAsset,
            'application/epub+zip',
            contentEncoding: '',
          );
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<CustomSchemeResponse> _assetResponse(
    String assetPath,
    String contentType, {
    String contentEncoding = 'utf-8',
  }) async {
    final bytes = await rootBundle.load(assetPath);
    return CustomSchemeResponse(
      contentEncoding: contentEncoding,
      contentType: contentType,
      data: Uint8List.sublistView(bytes),
    );
  }

  void _onReaderMessage(List<dynamic> arguments) {
    if (arguments.isEmpty || arguments.first is! Map) {
      return;
    }
    final message = arguments.first as Map<dynamic, dynamic>;
    switch (message['type']) {
      case 'ready':
        if (mounted) {
          setState(() => _readerReady = true);
        }
      case 'location':
        final locator = message['locator'];
        final progress = message['progress'];
        if (locator is! String || progress is! num) {
          return;
        }
        final location = ReaderLocation(
          locator: locator,
          progress: progress.toDouble(),
          displayLocation: message['displayLocation'] as String?,
        );
        _location = location;
        unawaited(
          widget.activityCoordinator.saveProgress(widget.session, location),
        );
      case 'error':
        final messageText = message['message'];
        if (mounted && messageText is String) {
          setState(() => _errorMessage = messageText);
        }
    }
  }

  Future<void> _goToNextPage() => _runReaderCommand('readenNext');

  Future<void> _goToPreviousPage() => _runReaderCommand('readenPrevious');

  Future<void> _runReaderCommand(String command) async {
    try {
      await _controller?.evaluateJavascript(source: 'window.$command();');
    } catch (_) {
      // The loading and error state already communicates any renderer issue.
    }
  }

  Future<void> _addBookmark() async {
    if (_bookmarkSaving) {
      return;
    }
    setState(() => _bookmarkSaving = true);
    try {
      await _runReaderCommand('readenCurrentLocation');
      final location = _location ?? _initialLocation;
      await widget.activityCoordinator.addBookmark(
        widget.session,
        ReaderBookmarkRequest(
          id: '${widget.session.bookId}-${DateTime.now().microsecondsSinceEpoch}',
          location: location,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Bookmark added')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the bookmark')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _bookmarkSaving = false);
      }
    }
  }

  Future<void> _closeReader() async {
    if (_closing) {
      return;
    }
    _closing = true;
    try {
      await widget.activityCoordinator.close(
        widget.session,
        _sessionHandle,
        ReaderSessionClose(
          location: _location ?? _initialLocation,
          closedAt: DateTime.now(),
        ),
      );
    } catch (_) {
      // The user should still be able to leave a book when storage fails.
    }
    if (mounted) {
      widget.onClose();
    }
  }

  void _retry() {
    setState(() {
      _errorMessage = null;
      _documentLoaded = false;
      _bookOpened = false;
      _readerReady = false;
    });
    unawaited(_controller?.reload());
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          unawaited(_closeReader());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.session.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Close reader',
            onPressed: _closeReader,
          ),
          actions: [
            IconButton(
              onPressed: _bookmarkSaving ? null : _addBookmark,
              icon: const Icon(Icons.bookmark_outline),
              tooltip: 'Add bookmark',
            ),
          ],
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final error = _errorMessage;
    if (error != null) {
      return _ReaderMessage(
        icon: Icons.error_outline,
        message: error,
        action: FilledButton.icon(
          onPressed: _retry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      );
    }
    final html = _readerHtmlContents;
    if (html == null) {
      return const _ReaderMessage(
        icon: Icons.menu_book_outlined,
        message: 'Preparing your offline reading surface…',
        action: CircularProgressIndicator(),
      );
    }
    return Stack(
      children: [
        InAppWebView(
          initialData: InAppWebViewInitialData(
            data: html,
            baseUrl: WebUri('readen://reader/index.html'),
          ),
          initialSettings: InAppWebViewSettings(
            resourceCustomSchemes: ['readen'],
            transparentBackground: false,
          ),
          onWebViewCreated: (controller) {
            _controller = controller;
            controller.addJavaScriptHandler(
              handlerName: 'readenReader',
              callback: _onReaderMessage,
            );
          },
          onLoadStop: (controller, url) {
            _documentLoaded = true;
            unawaited(_openBookIfReady());
          },
          onLoadResourceWithCustomScheme: (controller, request) {
            return _loadCustomResource(request);
          },
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ReaderNavigationButton(
                icon: Icons.chevron_left,
                tooltip: 'Previous page',
                onPressed: _goToPreviousPage,
              ),
              _ReaderNavigationButton(
                icon: Icons.chevron_right,
                tooltip: 'Next page',
                onPressed: _goToNextPage,
              ),
            ],
          ),
        ),
        if (!_readerReady)
          const Positioned.fill(
            child: IgnorePointer(
              child: ColoredBox(
                color: Color(0xCCF9F7F2),
                child: _ReaderMessage(
                  icon: Icons.menu_book_outlined,
                  message: 'Opening your book…',
                  action: CircularProgressIndicator(),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Map<String, Object> _displayValues(
    ReaderDisplayPreferences preferences,
    BuildContext context,
  ) {
    final theme = preferences.colorTheme;
    final dark = switch (theme) {
      ReaderColorTheme.dark => true,
      ReaderColorTheme.light || ReaderColorTheme.sepia => false,
      ReaderColorTheme.followApp =>
        Theme.of(context).brightness == Brightness.dark,
    };
    final background = switch (theme) {
      ReaderColorTheme.sepia => '#f4ecd8',
      _ when dark => '#17212f',
      _ => '#f9f7f2',
    };
    final foreground = dark ? '#f4f1e9' : '#17212f';
    final family = switch (preferences.fontFamily) {
      ReaderFontFamily.system => 'system-ui, sans-serif',
      ReaderFontFamily.serif => 'Georgia, serif',
      ReaderFontFamily.sansSerif => 'Arial, sans-serif',
    };
    return {
      'background': background,
      'foreground': foreground,
      'fontFamily': family,
      'fontSize': preferences.fontSize,
      'lineHeight': preferences.lineHeight,
      'horizontalMargin': preferences.horizontalMargin,
    };
  }
}

class _ReaderMessage extends StatelessWidget {
  const _ReaderMessage({
    required this.icon,
    required this.message,
    required this.action,
  });

  final IconData icon;
  final String message;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              action,
            ],
          ),
        ),
      ),
    );
  }
}

class _ReaderNavigationButton extends StatelessWidget {
  const _ReaderNavigationButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
      elevation: 2,
      shape: const CircleBorder(),
      child: IconButton(
        icon: Icon(icon),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }
}
