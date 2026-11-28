import '../../../core/errors/app_exception.dart';
import 'word_notebook_summary.dart';

/// Word entity returned by the NihongoHub word endpoints.
///
/// Field names are preserved in JSON mapping: `kannji`, `akusennto`.
class Word {
  const Word({
    required this.id,
    this.kannji,
    required this.kana,
    this.akusennto,
    required this.meaning,
    this.note,
    this.vocabularynotebooks = const <WordNotebookSummary>[],
  });

  final int id;
  final String? kannji;
  final String kana;
  final int? akusennto;
  final String meaning;
  final String? note;
  final List<WordNotebookSummary> vocabularynotebooks;

  factory Word.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final kannji = json['kannji'];
    final kana = json['kana'];
    final akusennto = json['akusennto'];
    final meaning = json['meaning'];
    final note = json['note'];
    final rawNotebooks = json['vocabularynotebooks'];

    if (id is! int || kana is! String || meaning is! String) {
      throw const AppException(
        AppErrorType.invalidResponse,
        message: 'Word response is missing id, kana or meaning',
      );
    }

    final notebooks = <WordNotebookSummary>[];
    if (rawNotebooks is List) {
      for (final raw in rawNotebooks) {
        if (raw is! Map) {
          throw const AppException(
            AppErrorType.invalidResponse,
            message: 'Word notebook summary is not an object',
          );
        }
        notebooks.add(
          WordNotebookSummary.fromJson(Map<String, dynamic>.from(raw)),
        );
      }
    }

    return Word(
      id: id,
      kannji: kannji is String ? kannji : null,
      kana: kana,
      akusennto: akusennto is int ? akusennto : null,
      meaning: meaning,
      note: note is String ? note : null,
      vocabularynotebooks: notebooks,
    );
  }
}
