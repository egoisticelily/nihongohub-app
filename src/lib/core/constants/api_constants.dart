/// Network-level constants shared by the API layer.
abstract final class ApiConstants {
  static const String apiPrefix = '/api/v1';

  static const String authLogin = '/auth/login';
  static const String userPasswordChange = '/user/password-change';
  static const String statusHeartbeat = '/status/heartbeat-detection';

  static const String notebooksList = '/vocabulary-notebooks/list';
  static const String notebooksSearchByTag =
      '/vocabulary-notebooks/search-by-tag';
  static const String notebooksCreate = '/vocabulary-notebooks/create';
  static const String notebooksUpdate = '/vocabulary-notebooks/update';
  static const String notebooksDelete = '/vocabulary-notebooks/delete';
  static const String notebooksDeleteBatch =
      '/vocabulary-notebooks/delete-batch';
  static const String notebooksAddWord =
      '/vocabulary-notebooks/addword-in-notebook';
  static const String notebooksRemoveWord =
      '/vocabulary-notebooks/removeword-in-notebook';

  static const String wordsSearch = '/words/search';
  static const String wordsSearchByNotebook = '/words/search-by-notebook';
  static const String wordsCreate = '/words/create';
  static const String wordsUpdate = '/words/update';
  static const String wordsDelete = '/words/delete';
  static const String wordsDeleteBatch = '/words/delete-batch';

  static const String jsonContentType = 'application/json';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
