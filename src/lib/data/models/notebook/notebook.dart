import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';

/// Notebook summary used by the list and detail UI.
///
/// Tags are internal metadata and are not shown or edited in the UI. `name`
/// and `note` are the user-editable fields.
class Notebook {
  const Notebook({
    required this.id,
    required this.name,
    this.note,
    this.tags = const <String>[],
  });

  final int id;
  final String name;
  final String? note;
  final List<String> tags;

  factory Notebook.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final note = json['note'];
    final rawTags = json['tags'];
    if (id is! int || name is! String) {
      throw const AppException(
        AppErrorType.invalidResponse,
        message: 'Notebook response is missing id or name',
      );
    }
    return Notebook(
      id: id,
      name: name,
      note: note is String ? note : null,
      tags: rawTags is List ? rawTags.whereType<String>().toList() : const [],
    );
  }

  bool get isVirtual => id == AppConstants.kDefaultNotebookId;

  bool get isReadOnly => isVirtual;
}
