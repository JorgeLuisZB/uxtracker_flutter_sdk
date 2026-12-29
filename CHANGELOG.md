## 1.0.0-beta.3

- Breaking: UxTracker is now called Cluphy. The package is `cluphy_flutter_sdk`, and the classes `Cluphy`, `CluphyConfig`
  and `CluphyNavigatorObserver`. The names of the methods stay.
- Native Android and iOS SDKs 1.0.0-beta.3. With CocoaPods, the line of `ios/Podfile` is now `pod 'CluphySDK'`.
- Create a new write key in the console: keys now start with `clu_pk_`.
- What an earlier version left on the phone is not read, so each installation counts as new once.
- Events are sent as soon as the app opens. Before, they could wait up to `flushIntervalSeconds`.

## 1.0.0-beta.2

- Native Android and iOS SDKs 1.0.0-beta.2: events stay on the phone until UxTracker confirms them. Before, they were deleted
  when something else answered, like a proxy or a wrong `serverUrl`.
- iOS: a very long `Retry-After` from the server no longer closes the app.
- `optOutByDefault` stores nothing until `optIn()`: `distinctId()` is null, and the installation and the open app are
  recorded when the person accepts. Before, that installation was never counted.
- `optOut()` and `optIn()` take effect at once, also for `isOptedOut()`, `identify()` and `register()`.
- A clock that goes back starts another session, instead of keeping the same one until it catches up.
- Events and screens with a blank name are ignored.
- iOS: names, ids and texts with emojis are measured as the server does, so it no longer refuses the longest ones.
- `locale` no longer includes the preferences of the phone, such as the calendar or the first day of the week.
- Automatic screens: add `UxTrackerNavigatorObserver` to the app's `navigatorObservers`.
- iOS: support for Swift Package Manager, which Flutter uses by default since 3.44. Remove the `pod 'UxTrackerSDK'`
  line from `ios/Podfile`, unless the app still uses CocoaPods for its plugins.

## 1.0.0-beta.1

- Rewritten as a thin wrapper over the native UxTracker Android and iOS SDKs 1.0.0-beta.1.
- New API: `UxTracker.initialize(UxTrackerConfig)`, `track`, `screen`, `identify`, `group`, `unsetGroup`,
  `register`, `unregister`, `reset`, `flush`, `optOut`, `optIn`, `isOptedOut`, `distinctId`.
- Breaking: replaces the 0.0.x `UxtrackerFlutterSdk` API and `UxTrackerSetup`.
