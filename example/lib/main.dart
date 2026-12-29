import 'package:flutter/material.dart';
import 'package:cluphy_flutter_sdk/cluphy_flutter_sdk.dart';

/// Run against a backend with, for example:
///   flutter run --dart-define=CLUPHY_WRITE_KEY=clu_pk_test_mx_… --dart-define=CLUPHY_SERVER_URL=http://localhost:9001
/// (Android emulator: http://10.0.2.2:9001)
const writeKey = String.fromEnvironment('CLUPHY_WRITE_KEY', defaultValue: 'clu_pk_test_mx_replace_me');
const serverUrl = String.fromEnvironment('CLUPHY_SERVER_URL', defaultValue: 'http://localhost:9001');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Cluphy.initialize(const CluphyConfig(writeKey: writeKey, serverUrl: serverUrl, debug: true));
  runApp(const ExampleApp());
}

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  String? _distinctId;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final id = await Cluphy.distinctId();
    if (mounted) setState(() => _distinctId = id);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorObservers: [CluphyNavigatorObserver()],
      home: Scaffold(
        appBar: AppBar(title: const Text('Cluphy example')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('distinct_id: ${_distinctId ?? '…'}', key: const Key('distinctId')),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('track'),
              onPressed: () => Cluphy.track('Button tapped', properties: {'button': 'track', 'at': DateTime.now()}),
              child: const Text('Track event'),
            ),
            Builder(
              builder: (context) => FilledButton(
                key: const Key('screen'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  settings: const RouteSettings(name: 'Example details'),
                  builder: (_) => Scaffold(appBar: AppBar(title: const Text('Details'))),
                )),
                child: const Text('Open a screen'),
              ),
            ),
            FilledButton(
              key: const Key('identify'),
              onPressed: () async {
                await Cluphy.identify('example_user', traits: {'plan': 'premium'});
                await _refresh();
              },
              child: const Text('Identify'),
            ),
            FilledButton(
              key: const Key('reset'),
              onPressed: () async {
                await Cluphy.reset();
                await _refresh();
              },
              child: const Text('Reset'),
            ),
            FilledButton(
              key: const Key('flush'),
              onPressed: Cluphy.flush,
              child: const Text('Flush'),
            ),
          ],
        ),
      ),
    );
  }
}
