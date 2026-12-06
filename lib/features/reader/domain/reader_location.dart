class ReaderLocation {
  const ReaderLocation({
    required this.locator,
    required this.progress,
    this.displayLocation,
  });

  final String locator;
  final String? displayLocation;
  final double progress;

  double get boundedProgress => progress.clamp(0, 1).toDouble();

  bool get isComplete => boundedProgress >= 1;
}

class ReaderBookmarkRequest {
  const ReaderBookmarkRequest({
    required this.id,
    required this.location,
    this.label,
  });

  final String id;
  final ReaderLocation location;
  final String? label;
}

class ReaderSessionHandle {
  const ReaderSessionHandle({required this.id, required this.openedAt});

  final String id;
  final DateTime openedAt;
}

class ReaderSessionClose {
  const ReaderSessionClose({required this.location, required this.closedAt});

  final ReaderLocation location;
  final DateTime closedAt;
}
