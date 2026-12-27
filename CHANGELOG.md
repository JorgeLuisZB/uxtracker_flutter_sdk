## 1.0.0-beta.2

- Native Android and iOS SDKs 1.0.0-beta.2: events stay on the phone until UxTracker confirms them. Before, they were deleted
  when something else answered, like a proxy or a wrong `serverUrl`.
- iOS: a very long `Retry-After` from the server no longer closes the app.
- Automatic screens: add `UxTrackerNavigatorObserver` to the app's `navigatorObservers`.
- iOS: support for Swift Package Manager, which Flutter uses by default since 3.44. Remove the `pod 'UxTrackerSDK'`
  line from `ios/Podfile`, unless the app still uses CocoaPods for its plugins.

## 1.0.0-beta.1

- Rewritten as a thin wrapper over the native UxTracker Android and iOS SDKs 1.0.0-beta.1 (ingestion protocol v1).
- New API: `UxTracker.initialize(UxTrackerConfig)`, `track`, `screen`, `identify`, `group`, `unsetGroup`,
  `register`, `unregister`, `reset`, `flush`, `optOut`, `optIn`, `isOptedOut`, `distinctId`.
- Breaking: replaces the 0.0.x `UxtrackerFlutterSdk` API and `UxTrackerSetup`.
