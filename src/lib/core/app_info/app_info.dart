/// Version information shown on the About page and in self-test reports.
class AppInfo {
  const AppInfo({required this.version, required this.buildNumber});

  static const AppInfo fallback = AppInfo(version: '1.0.0', buildNumber: '1');

  final String version;
  final String buildNumber;

  String get displayVersion =>
      buildNumber.isEmpty ? version : '$version ($buildNumber)';
}
