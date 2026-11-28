/// Route paths used by the app.
///
/// Top-level tab paths are rendered by the `StatefulShellRoute`; secondary
/// pages are full-screen routes pushed above the shell.
abstract final class RoutePaths {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String setupServer = '/setup/server';

  static const String notebooks = '/notebooks';
  static const String notebooksNew = '/notebooks/new';
  static String notebookDetail(int id) => '/notebooks/$id';
  static String notebookEdit(int id) => '/notebooks/$id/edit';

  static const String wordSearch = '/search';
  static const String wordsNew = '/words/new';
  static String wordDetail(int id) => '/words/$id';
  static String wordEdit(int id) => '/words/$id/edit';

  static const String practice = '/practice';
  static const String practiceScope = '/practice/scope';
  static const String practiceSession = '/practice/session';

  static const String settings = '/settings';
  static const String settingsServer = '/settings/server';
  static const String settingsPassword = '/settings/password';
  static const String settingsLanguage = '/settings/language';
  static const String settingsStorage = '/settings/storage';
  static const String settingsAbout = '/settings/about';
  static const String settingsAboutTerms = '/settings/about/terms';
  static const String settingsAboutPrivacy = '/settings/about/privacy';
  static const String settingsAboutSelfTest = '/settings/about/self-test';
}
