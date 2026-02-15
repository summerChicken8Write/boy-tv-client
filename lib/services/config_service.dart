import 'package:hive_flutter/hive_flutter.dart';

class ConfigService {
  static const String _boxName = 'app_config';
  static const String _hostKey = 'host';
  static const String _portKey = 'port';

  // 默认服务器地址（你要求本地调试也使用该地址）
  static const String _defaultHost = '124.70.95.93';
  static const String _defaultPort = '9000';

  static Box? _box;

  // 初始化 Hive Box
  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
    // 如果之前没有保存过配置，使用环境相关的默认值
    if (!_box!.containsKey(_hostKey)) {
      await _box!.put(_hostKey, _defaultHost);
    }
    if (!_box!.containsKey(_portKey)) {
      await _box!.put(_portKey, _defaultPort);
    }
  }

  // 获取主机地址
  static String getHost() {
    return _box?.get(_hostKey, defaultValue: _defaultHost) ?? _defaultHost;
  }

  // 获取端口
  static String getPort() {
    return _box?.get(_portKey, defaultValue: _defaultPort) ?? _defaultPort;
  }

  // 设置主机地址
  static Future<void> setHost(String host) async {
    await _box?.put(_hostKey, host);
  }

  // 设置端口
  static Future<void> setPort(String port) async {
    await _box?.put(_portKey, port);
  }

  // 重置为默认值
  static Future<void> resetToDefault() async {
    await _box?.put(_hostKey, _defaultHost);
    await _box?.put(_portKey, _defaultPort);
  }

  // 获取默认主机（用于显示）
  static String getDefaultHost() {
    return _defaultHost;
  }
}
