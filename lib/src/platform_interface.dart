import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'method_channel.dart';

/// Transport between Dart and the native SDKs. Replaceable in tests.
abstract class CluphyPlatform extends PlatformInterface {
  CluphyPlatform() : super(token: _token);

  static final Object _token = Object();

  static CluphyPlatform _instance = MethodChannelCluphy();

  static CluphyPlatform get instance => _instance;

  static set instance(CluphyPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Invokes a native method. Implementations must not throw.
  Future<T?> invoke<T>(String method, [Map<String, Object?>? arguments]);
}
