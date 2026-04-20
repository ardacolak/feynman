import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_remote_config_datasource.dart';

class AiProvider extends ChangeNotifier {
  AiProvider({
    AiRemoteConfigDatasource? remoteConfigDatasource,
  }) : _remoteConfigDatasource =
            remoteConfigDatasource ?? AiRemoteConfigDatasource.instance;

  final AiRemoteConfigDatasource _remoteConfigDatasource;
  AiConfig _config = AiDefaults.config();
  bool _initialized = false;

  AiConfig get config => _config;
  bool get initialized => _initialized;
  bool get isEnabled => _config.enabled;
  String get statusLabel =>
      _config.enabled ? 'Enabled: ${_config.modelName}' : 'Disabled';

  Future<void> load() async {
    _config = await _remoteConfigDatasource.load();
    _initialized = true;
    notifyListeners();
  }
}
