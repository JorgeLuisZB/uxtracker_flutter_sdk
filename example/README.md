# UxTracker example

An app with one button for each thing the SDK does. The integration test uses it to send every kind of event.

It needs a running UxTracker backend and the write key of a test project:

```bash
flutter run \
  --dart-define=UXTRACKER_WRITE_KEY=uxt_pk_test_mx_… \
  --dart-define=UXTRACKER_SERVER_URL=http://localhost:9001   # Android emulator: http://10.0.2.2:9001

flutter test integration_test -d <device> \
  --dart-define=UXTRACKER_WRITE_KEY=uxt_pk_test_mx_… \
  --dart-define=UXTRACKER_SERVER_URL=http://localhost:9001
```

It uses the published native SDKs. To use local ones, see "Local development" in the guide of the plugin.
