import 'reader_session.dart';

enum ReaderEngineStatus { unavailable, ready }

abstract interface class ReaderEngine {
  ReaderEngineStatus supports(ReaderSession session);
}

class PendingReaderEngine implements ReaderEngine {
  const PendingReaderEngine();

  @override
  ReaderEngineStatus supports(ReaderSession session) =>
      ReaderEngineStatus.unavailable;
}

/// The first production engine: EPUB.js in an isolated, offline WebView.
class EpubJsReaderEngine implements ReaderEngine {
  const EpubJsReaderEngine();

  @override
  ReaderEngineStatus supports(ReaderSession session) {
    return switch (session.edition) {
      ReaderEdition.reflowable => ReaderEngineStatus.ready,
      ReaderEdition.fixedPage => ReaderEngineStatus.unavailable,
    };
  }
}
