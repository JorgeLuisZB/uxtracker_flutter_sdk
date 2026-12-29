import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:cluphy_flutter_sdk/cluphy_flutter_sdk.dart';

/// Runs on a simulator or emulator against a real backend:
///   flutter test integration_test --dart-define=CLUPHY_WRITE_KEY=… --dart-define=CLUPHY_SERVER_URL=…
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const writeKey = String.fromEnvironment('CLUPHY_WRITE_KEY');
  const serverUrl = String.fromEnvironment('CLUPHY_SERVER_URL');

  testWidgets('sends every call through the native SDK', (tester) async {
    await Cluphy.track('Called before initialize', properties: {'buffered': true});
    await Cluphy.initialize(const CluphyConfig(writeKey: writeKey, serverUrl: serverUrl, debug: true));

    final anonymousId = await Cluphy.distinctId();
    expect(anonymousId, isNotNull);

    await Cluphy.register({'app_theme': 'dark'});
    await Cluphy.track('Order completed', properties: {
      'shipping': 'express',
      'order_number': 1234,
      'total': 598.5,
      'vip': true,
      'tags': ['gift'],
      'when': DateTime.utc(2026, 9, 16),
    });
    await Cluphy.screen('Dashboard');
    await Cluphy.identify('flutter_e2e_user', traits: {'plan': 'premium'});
    await Cluphy.group('company', 'company_417', traits: {'name': 'Compañía Centro'});
    await Cluphy.track('Invoice downloaded', properties: {'pages': 3});

    expect(await Cluphy.distinctId(), 'flutter_e2e_user');
    expect(await Cluphy.isOptedOut(), isFalse);

    await Cluphy.flush();
    // ignore: avoid_print
    print('E2E anonymous_id=$anonymousId');
  });
}
