import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'platform_interface.dart';

class MethodChannelCluphy extends CluphyPlatform {
  @visibleForTesting
  final MethodChannel channel = const MethodChannel('com.wzagroup.cluphy/flutter');

  /// Analytics must never break the app: platform errors are logged in debug builds and swallowed.
  @override
  Future<T?> invoke<T>(String method, [Map<String, Object?>? arguments]) async {
    try {
      return await channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (e) {
      debugPrint('Cluphy: $method failed: ${e.code} ${e.message}');
    } on MissingPluginException {
      debugPrint('Cluphy: native plugin not available ($method ignored)');
    }
    return null;
  }
}
