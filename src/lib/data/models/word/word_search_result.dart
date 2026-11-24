import '../../../core/errors/app_exception.dart';
import '../common/api_message.dart';
import 'word.dart';

/// Result of `/words/search` and `/words/search-by-notebook`.
class WordSearchResult {
  const WordSearchResult({required this.words, required this.messages});

  final List<Word> words;
  final List<ApiMessage> messages;

  factory WordSearchResult.fromJson(Map<String, dynamic> json) {
    final rawWords = json['words'];
    if (rawWords is! List) {
      throw const AppException(
        AppErrorType.invalidResponse,
        message: 'Word list response is missing words',
      );
    }

    final words = <Word>[];
    for (final raw in rawWords) {
      if (raw is! Map) {
        throw const AppException(
          AppErrorType.invalidResponse,
          message: 'Word list contains a non-object item',
        );
      }
      words.add(Word.fromJson(Map<String, dynamic>.from(raw)));
    }

    return WordSearchResult(
      words: words,
      messages: ApiMessage.listFrom(json['messages']),
    );
  }
}
