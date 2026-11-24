/// Application-wide constants.
abstract final class AppConstants {
  /// Virtual default notebook id. It is only rendered when the backend returns
  /// it; the UI must never inject it before the response.
  static const int kDefaultNotebookId = -1;
}
