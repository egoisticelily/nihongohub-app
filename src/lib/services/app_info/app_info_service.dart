import 'package:package_info_plus/package_info_plus.dart';

import '../../core/app_info/app_info.dart';

/// Reads the installed application version.
class AppInfoService {
  Future<AppInfo> load() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return AppInfo(version: info.version, buildNumber: info.buildNumber);
    } catch (_) {
      return AppInfo.fallback;
    }
  }
}
