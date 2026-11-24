import '../../../core/errors/app_exception.dart';

/// Real notebook association summary embedded in a word response.
///
/// This list never contains the virtual default notebook (`id: -1`).
class WordNotebookSummary {
  const WordNotebookSummary({
    required this.id,
    required this.name,
    this.tags = const <String>[],
  });

  final int id;
  final String name;
  final List<String> tags;

  factory WordNotebookSummary.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final rawTags = json['tags'];
    if (id is! int || name is! String) {
      throw const AppException(
        AppErrorType.invalidResponse,
        message: 'Word notebook summary is missing id or name',
      );
    }
    return WordNotebookSummary(
      id: id,
      name: name,
      tags: rawTags is List ? rawTags.whereType<String>().toList() : const [],
    );
  }
}
