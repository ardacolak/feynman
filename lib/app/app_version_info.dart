import 'package:ogrenme_ui_clone/app/app_environment.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppVersionInfo {
  const AppVersionInfo({
    required this.appName,
    required this.version,
    required this.buildNumber,
    required this.releaseChannelLabel,
  });

  final String appName;
  final String version;
  final String buildNumber;
  final String releaseChannelLabel;

  String get versionLabel => version.trim().isEmpty ? '-' : version.trim();

  String get buildLabel =>
      buildNumber.trim().isEmpty ? '-' : buildNumber.trim();

  static Future<AppVersionInfo> load() async {
    try {
      final package = await PackageInfo.fromPlatform();
      return AppVersionInfo(
        appName: package.appName.trim().isEmpty ? 'Feynman AI' : package.appName,
        version: package.version,
        buildNumber: package.buildNumber,
        releaseChannelLabel: _releaseChannelLabel(),
      );
    } catch (_) {
      return AppVersionInfo(
        appName: 'Feynman AI',
        version: '-',
        buildNumber: '-',
        releaseChannelLabel: _releaseChannelLabel(),
      );
    }
  }

  static String _releaseChannelLabel() {
    switch (AppEnvironment.releaseChannel.trim().toLowerCase()) {
      case 'closed-test':
      case 'closed_test':
        return 'Closed Test';
      case 'internal':
        return 'Internal';
      case 'production':
        return 'Production';
      case 'debug':
        return 'Debug';
      default:
        final value = AppEnvironment.releaseChannel.trim();
        return value.isEmpty ? 'Closed Test' : value;
    }
  }
}
