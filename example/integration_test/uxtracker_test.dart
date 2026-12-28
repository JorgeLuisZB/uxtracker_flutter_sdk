import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:uxtracker_flutter_sdk/uxtracker_flutter_sdk.dart';

/// Runs on a simulator or emulator against a real backend:
///   flutter test integration_test --dart-define=UXTRACKER_WRITE_KEY=… --dart-define=UXTRACKER_SERVER_URL=…
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const writeKey = String.fromEnvironment('UXTRACKER_WRITE_KEY');
  const serverUrl = String.fromEnvironment('UXTRACKER_SERVER_URL');

  testWidgets('sends every call through the native SDK', (tester) async {
    await UxTracker.track('Called before initialize', properties: {'buffered': true});
    await UxTracker.initialize(const UxTrackerConfig(writeKey: writeKey, serverUrl: serverUrl, debug: true));

    final anonymousId = await UxTracker.distinctId();
    expect(anonymousId, isNotNull);

    await UxTracker.register({'app_theme': 'dark'});
    await UxTracker.track('Order completed', properties: {
      'shipping': 'express',
      'order_number': 1234,
      'total': 598.5,
      'vip': true,
      'tags': ['gift'],
      'when': DateTime.utc(2026, 9, 16),
    });
    await UxTracker.screen('Dashboard');
    await UxTracker.identify('flutter_e2e_user', traits: {'plan': 'premium'});
    await UxTracker.group('company', 'company_417', traits: {'name': 'Compañía Centro'});
    await UxTracker.track('Invoice downloaded', properties: {'pages': 3});

    expect(await UxTracker.distinctId(), 'flutter_e2e_user');
    expect(await UxTracker.isOptedOut(), isFalse);

    await UxTracker.flush();
    // ignore: avoid_print
    print('E2E anonymous_id=$anonymousId');
  });
}
