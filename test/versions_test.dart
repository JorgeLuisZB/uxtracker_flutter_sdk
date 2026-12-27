import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:uxtracker_flutter_sdk/uxtracker_flutter_sdk.dart';

/// Each platform declares its versions in its own file, and nothing else notices when one is forgotten.
void main() {
  String find(String path, String pattern) =>
      RegExp(pattern, multiLine: true).firstMatch(File(path).readAsStringSync())?.group(1) ?? 'not found in $path';

  test('the plugin says the same version everywhere', () {
    expect(
      {
        find('pubspec.yaml', r'^version: (\S+)'),
        find('android/build.gradle', r'^version = "(.+)"'),
        find('ios/uxtracker_flutter_sdk.podspec', r"s\.version\s+= '(.+)'"),
        find('README.md', r'ref: (\S+)'),
      },
      {UxTracker.version},
    );
  });

  test('CocoaPods and Swift Package Manager bring the same native SDK', () {
    expect(
      {
        find('ios/uxtracker_flutter_sdk/Package.swift', r'uxtracker-ios-sdk\.git", exact: "(.+)"'),
        find('README.md', r":tag => '(.+)'"),
      },
      {find('ios/uxtracker_flutter_sdk.podspec', r"s\.dependency 'UxTrackerSDK', '(.+)'")},
    );
  });
}
