Pod::Spec.new do |s|
  s.name             = 'cluphy_flutter_sdk'
  s.version          = '1.0.0-beta.3'
  s.summary          = 'Cluphy product analytics for Flutter.'
  s.description      = 'Flutter wrapper over the native Cluphy iOS SDK.'
  s.homepage         = 'https://github.com/JorgeLuisZB/cluphy_flutter_sdk'
  s.license          = { :type => 'Commercial', :file => '../LICENSE' }
  s.author           = { 'WZA Group' => 'legal@wzagroup.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'cluphy_flutter_sdk/Sources/cluphy_flutter_sdk/**/*.swift'
  s.dependency 'Flutter'
  # Only for apps that use CocoaPods: the others take it from cluphy_flutter_sdk/Package.swift.
  # Local development against an unpublished native SDK: in the app's ios/Podfile, inside the Runner target,
  #   pod 'CluphySDK', :path => '/path/to/cluphy-ios-sdk'
  s.dependency 'CluphySDK', '1.0.0-beta.3'
  s.platform = :ios, '13.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.9'
  s.resource_bundles = { 'cluphy_flutter_sdk_privacy' => ['cluphy_flutter_sdk/Sources/cluphy_flutter_sdk/PrivacyInfo.xcprivacy'] }
end
