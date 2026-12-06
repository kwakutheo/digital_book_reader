import 'reader_location.dart';

/// The semantic kind of mark supplied by a reading renderer.
///
/// A renderer keeps ownership of its selection mechanics; READEN only stores
/// the durable location and reader-facing annotation data.
enum ReaderAnnotationType { highlight, note }

class ReaderAnnotationRequest {
  const ReaderAnnotationRequest({
    required this.id,
    required this.type,
    required this.location,
    this.selectedText,
    this.color,
    this.note,
  });

  final String id;
  final ReaderAnnotationType type;
  final ReaderLocation location;
  final String? selectedText;
  final String? color;
  final String? note;
}
