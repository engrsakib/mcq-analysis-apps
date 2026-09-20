import 'package:package_info_plus/package_info_plus.dart';

/// Cached app version from the installed package (see pubspec `version:`).
class AppVersionLoader {
  AppVersionLoader._();

  static Future<PackageInfo>? _packageInfoFuture;

  static Future<PackageInfo> loadPackageInfo() {
    return _packageInfoFuture ??= PackageInfo.fromPlatform();
  }

  /// e.g. `v3.0.0+1` from `version: 3.0.0+1` in pubspec.yaml.
  static Future<String> displayLabel() async {
    final info = await loadPackageInfo();
    final build = info.buildNumber.trim();
    if (build.isNotEmpty) {
      return 'v${info.version}+$build';
    }
    return 'v${info.version}';
  }
}
