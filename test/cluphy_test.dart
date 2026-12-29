import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:cluphy_flutter_sdk/src/method_channel.dart';
import 'package:cluphy_flutter_sdk/src/platform_interface.dart';
import 'package:cluphy_flutter_sdk/cluphy_flutter_sdk.dart';

class _RecordingPlatform extends CluphyPlatform with MockPlatformInterfaceMixin {
  final calls = <MethodCall>[];
  Object? reply;

  @override
  Future<T?> invoke<T>(String method, [Map<String, Object?>? arguments]) async {
    calls.add(MethodCall(method, arguments));
    return reply as T?;
  }
}

enum Plan { premium }

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Cluphy', () {
    late _RecordingPlatform platform;

    setUp(() {
      platform = _RecordingPlatform();
      CluphyPlatform.instance = platform;
    });

    test('initialize sends the config and identifies the wrapper', () async {
      await Cluphy.initialize(const CluphyConfig(writeKey: 'clu_pk_test_mx_k', serverUrl: 'https://i.test', flushAt: 5, debug: true));

      final call = platform.calls.single;
      expect(call.method, 'initialize');
      expect(call.arguments, containsPair('writeKey', 'clu_pk_test_mx_k'));
      expect(call.arguments, containsPair('flushAt', 5));
      expect(call.arguments, containsPair('debug', true));
      expect(call.arguments, containsPair('wrapperName', 'cluphy-flutter'));
      expect(call.arguments, containsPair('wrapperVersion', Cluphy.version));
    });

    test('every API method maps to its native call', () async {
      await Cluphy.track('Order completed', properties: {'total': 598.5});
      await Cluphy.screen('Dashboard');
      await Cluphy.identify('user_1', traits: {'plan': 'premium'});
      await Cluphy.group('company', 'company_417', traits: {'name': 'Acme'});
      await Cluphy.unsetGroup('company');
      await Cluphy.register({'theme': 'dark'});
      await Cluphy.unregister('theme');
      await Cluphy.reset();
      await Cluphy.flush();
      await Cluphy.optOut();
      await Cluphy.optIn();

      expect(platform.calls.map((c) => c.method), [
        'track', 'screen', 'identify', 'group', 'unsetGroup', 'register', 'unregister', 'reset', 'flush', 'optOut', 'optIn',
      ]);
      expect(platform.calls[0].arguments, {'name': 'Order completed', 'properties': {'total': 598.5}});
      expect(platform.calls[2].arguments, {'userId': 'user_1', 'traits': {'plan': 'premium'}});
      expect(platform.calls[3].arguments, {'groupType': 'company', 'groupKey': 'company_417', 'traits': {'name': 'Acme'}});
    });

    test('values the channel can\'t carry are converted or dropped', () async {
      await Cluphy.track('Converted', properties: {
        'when': DateTime.utc(2026, 9, 16, 18, 3, 58),
        'link': Uri.parse('https://x.test/a'),
        'plan': Plan.premium,
        'tags': {'gift', 'fragile'},
        'nested': {1: 'dropped key', 'ok': double.nan, 'fine': 1.5},
        'nan': double.infinity,
        'object': Object(),
        'none': null,
      });

      final properties = (platform.calls.single.arguments as Map)['properties'] as Map;
      expect(properties['when'], '2026-09-16T18:03:58.000Z');
      expect(properties['link'], 'https://x.test/a');
      expect(properties['plan'], 'premium');
      expect(properties['tags'], ['gift', 'fragile']);
      expect(properties['nested'], {'fine': 1.5});
      expect(properties.containsKey('nan'), isFalse);
      expect(properties.containsKey('object'), isFalse);
      expect(properties.containsKey('none'), isTrue);
    });

    test('queries return native values with safe defaults', () async {
      expect(await Cluphy.isOptedOut(), isFalse);
      platform.reply = 'user_1';
      expect(await Cluphy.distinctId(), 'user_1');
    });
  });

  group('MethodChannelCluphy', () {
    final channelPlatform = MethodChannelCluphy();

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channelPlatform.channel, null);
    });

    test('never throws when the native side fails or is missing', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channelPlatform.channel, (call) async {
        throw PlatformException(code: 'boom');
      });
      CluphyPlatform.instance = channelPlatform;
      await expectLater(Cluphy.track('x'), completes);
      expect(await Cluphy.isOptedOut(), isFalse);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channelPlatform.channel, null);
      await expectLater(Cluphy.flush(), completes);
    });
  });
}
