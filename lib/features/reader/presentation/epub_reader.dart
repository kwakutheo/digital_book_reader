import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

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
    this.initialLocator,
    super.key,
  });

  final ReaderSession session;
  final ReaderActivityCoordinator activityCoordinator;
  final ReaderDisplayPreferences displayPreferences;
  final VoidCallback onClose;
  final String? initialLocator;

  @override
  State<EpubReader> createState() => _EpubReaderState();
}

class _EpubReaderState extends State<EpubReader> {
  static const _readerIndexUrl = 'readen://reader/index.html';
  static const _readerHtmlAsset = 'assets/reader_engine/reader.html';
  static const _epubJsAsset = 'assets/reader_engine/epubjs/epub.min.js';
  static const _jsZipAsset = 'assets/reader_engine/epubjs/jszip.min.js';

  static Future<WebViewEnvironment?>? _windowsWebViewEnvironmentFuture;

  late final ReaderSessionHandle _sessionHandle;
  late Future<void> _preparation;

  InAppWebViewController? _controller;
  WebViewEnvironment? _webViewEnvironment;
  ReaderLocation? _location;
  String? _restoredLocator;
  String? _errorMessage;
  String? _lastDisplayJson;
  bool _environmentReady = false;
  bool _documentLoaded = false;
  bool _bookOpened = false;
  bool _readerReady = false;
  bool _sessionStarted = false;
  bool _closing = false;
  bool _bookmarkSaving = false;
  int _webViewEpoch = 0;

  @override
  void initState() {
    super.initState();
    final openedAt = DateTime.now();
    _sessionHandle = ReaderSessionHandle(
      id: '${widget.session.bookId}-${openedAt.microsecondsSinceEpoch}',
      openedAt: openedAt,
    );
    _preparation = _prepareReader();
  }

  @override
  void didUpdateWidget(covariant EpubReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.displayPreferences != widget.displayPreferences) {
      _syncDisplayPreferencesIfNeeded();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncDisplayPreferencesIfNeeded();
  }

  @override
  void dispose() {
    if (_sessionStarted && !_closing) {
      _closing = true;
      unawaited(
        widget.activityCoordinator
            .close(
              widget.session,
              _sessionHandle,
              ReaderSessionClose(
                location: _location,
                closedAt: DateTime.now(),
              ),
            )
            .catchError((_) {}),
      );
    }
    super.dispose();
  }

  Future<void> _prepareReader() async {
    await Future.wait([
      _prepareWebViewEnvironment(),
      _prepareReadingSession(),
    ]);
  }

  Future<void> _prepareWebViewEnvironment() async {
    try {
      final environment = await _ensureWindowsWebViewEnvironment();
      if (!mounted) {
        return;
      }
      setState(() {
        _webViewEnvironment = environment;
        _environmentReady = true;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage =
            'The offline reading surface could not be initialized on this device.';
      });
    }
  }

  static Future<WebViewEnvironment?> _ensureWindowsWebViewEnvironment() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return Future.value(null);
    }
    return _windowsWebViewEnvironmentFuture ??=
        _createWindowsWebViewEnvironment().catchError((Object error) {
          _windowsWebViewEnvironmentFuture = null;
          throw error;
        });
  }

  static Future<WebViewEnvironment> _createWindowsWebViewEnvironment() async {
    final supportDir = await getApplicationSupportDirectory();
    final userDataFolder = path.join(supportDir.path, 'webview2');
    return WebViewEnvironment.create(
      settings: WebViewEnvironmentSettings(
        userDataFolder: userDataFolder,
        customSchemeRegistrations: [
          CustomSchemeRegistration(
            scheme: 'readen',
            hasAuthorityComponent: true,
            treatAsSecure: true,
          ),
        ],
      ),
    );
  }

  Future<void> _prepareReadingSession() async {
    try {
      final explicitLocator = widget.initialLocator?.trim();
      final restored = (explicitLocator != null && explicitLocator.isNotEmpty)
          ? ReaderLocation(locator: explicitLocator, progress: 0)
          : await widget.activityCoordinator.restoreLocation(widget.session);
      if (explicitLocator == null || explicitLocator.isEmpty) {
        _location = restored;
      }
      _restoredLocator = restored?.locator;
      await widget.activityCoordinator.begin(
        widget.session,
        _sessionHandle,
        restoredLocation: restored,
      );
      _sessionStarted = true;
    } catch (_) {
      // The reader remains usable even if local activity persistence is
      // temporarily unavailable. The next location event will retry saving.
      final explicitLocator = widget.initialLocator?.trim();
      if (explicitLocator != null && explicitLocator.isNotEmpty) {
        _restoredLocator ??= explicitLocator;
      }
    }
  }

  ReaderLocation get _initialLocation => const ReaderLocation(
    locator: 'epubcfi(/6/2!)',
    progress: 0,
    displayLocation: 'Start',
  );

  Future<void> _openBookIfReady() async {
    if (_bookOpened ||
        !_documentLoaded ||
        _controller == null ||
        !_environmentReady) {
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
      final encodedDisplay = jsonEncode(display);
      _lastDisplayJson = encodedDisplay;
      final assetUrl =
          'readen://reader/book/${Uri.encodeComponent(widget.session.assetPath)}';
      await controller.evaluateJavascript(
        source:
            'window.readenOpen('
            '${jsonEncode(assetUrl)}, '
            '${jsonEncode(_restoredLocator)}, '
            '$encodedDisplay'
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

  void _syncDisplayPreferencesIfNeeded() {
    if (!_readerReady || _controller == null || !mounted) {
      return;
    }
    final display = _displayValues(widget.displayPreferences, context);
    final encodedDisplay = jsonEncode(display);
    if (encodedDisplay == _lastDisplayJson) {
      return;
    }
    _lastDisplayJson = encodedDisplay;
    unawaited(
      _controller
          ?.evaluateJavascript(
            source: 'window.readenApplyDisplay($encodedDisplay);',
          )
          .catchError((_) {}),
    );
  }

  Future<CustomSchemeResponse?> _loadCustomResource(
    WebResourceRequest request,
  ) async {
    try {
      final url = Uri.parse(request.url.toString());
      if (url.scheme != 'readen' || url.host != 'reader') {
        return null;
      }
      final isWindows =
          !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
      if (url.path == '/index.html') {
        return _assetResponse(
          _readerHtmlAsset,
          isWindows ? 'text/html; charset=utf-8' : 'text/html',
          contentEncoding: isWindows ? '' : 'utf-8',
        );
      }
      if (url.path == '/engine/epub.min.js') {
        return _assetResponse(
          _epubJsAsset,
          isWindows
              ? 'application/javascript; charset=utf-8'
              : 'application/javascript',
          contentEncoding: isWindows ? '' : 'utf-8',
        );
      }
      if (url.path == '/engine/jszip.min.js') {
        return _assetResponse(
          _jsZipAsset,
          isWindows
              ? 'application/javascript; charset=utf-8'
              : 'application/javascript',
          contentEncoding: isWindows ? '' : 'utf-8',
        );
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
    required String contentEncoding,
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
          _syncDisplayPreferencesIfNeeded();
        }
      case 'location':
        final location = _parseLocation(message);
        if (location == null) {
          return;
        }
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

  ReaderLocation? _parseLocation(Map<dynamic, dynamic> message) {
    final locator = message['locator'];
    final progress = message['progress'];
    if (locator is! String || progress is! num) {
      return null;
    }
    return ReaderLocation(
      locator: locator,
      progress: progress.toDouble(),
      displayLocation: message['displayLocation'] as String?,
    );
  }

  Future<void> _refreshCurrentLocation() async {
    final controller = _controller;
    if (controller == null || !_readerReady) {
      return;
    }
    try {
      final result = await controller
          .callAsyncJavaScript(
            functionBody: 'return await window.readenCurrentLocation();',
          )
          .timeout(const Duration(seconds: 2));
      final value = result?.value;
      if (value is Map) {
        final parsed = _parseLocation(value);
        if (parsed != null) {
          _location = parsed;
        }
      }
    } catch (_) {
      // Keep the latest recorded location if the WebView cannot respond.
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
      await _refreshCurrentLocation();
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
    await _refreshCurrentLocation();
    _closing = true;
    try {
      await widget.activityCoordinator.close(
        widget.session,
        _sessionHandle,
        ReaderSessionClose(
          location: _location,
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
      _controller = null;
      _webViewEpoch++;
      if (!_environmentReady) {
        _preparation = _prepareReader();
      }
    });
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
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowRight): _goToNextPage,
          const SingleActivator(LogicalKeyboardKey.pageDown): _goToNextPage,
          const SingleActivator(LogicalKeyboardKey.arrowLeft):
              _goToPreviousPage,
          const SingleActivator(LogicalKeyboardKey.pageUp): _goToPreviousPage,
        },
        child: Focus(
          autofocus: true,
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
        ),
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
    if (!_environmentReady) {
      return const _ReaderMessage(
        icon: Icons.menu_book_outlined,
        message: 'Preparing your offline reading surface…',
        action: CircularProgressIndicator(),
      );
    }
    final display = _displayValues(widget.displayPreferences, context);
    final overlayBackground = _colorFromHex(
      display['background']! as String,
    ).withValues(alpha: 0.85);
    final overlayForeground = _colorFromHex(display['foreground']! as String);

    return Stack(
      children: [
        InAppWebView(
          key: ValueKey('reader-webview-$_webViewEpoch'),
          webViewEnvironment: _webViewEnvironment,
          initialUrlRequest: URLRequest(url: WebUri(_readerIndexUrl)),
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
          onReceivedError: (controller, request, error) {
            if (request.isForMainFrame == true && mounted) {
              setState(() {
                _errorMessage =
                    'The offline reading surface could not be loaded.';
              });
            }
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
          Positioned.fill(
            child: IgnorePointer(
              child: ColoredBox(
                color: overlayBackground,
                child: _ReaderMessage(
                  icon: Icons.menu_book_outlined,
                  message: 'Opening your book…',
                  textColor: overlayForeground,
                  action: const CircularProgressIndicator(),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Color _colorFromHex(String hex) {
    final normalized = hex.startsWith('#') ? hex.substring(1) : hex;
    final value = int.tryParse(normalized, radix: 16);
    if (value == null) {
      return const Color(0xFFF9F7F2);
    }
    return Color(0xFF000000 | value);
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
    this.textColor,
  });

  final IconData icon;
  final String message;
  final Widget action;
  final Color? textColor;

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
                color: textColor ?? Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: textColor),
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
