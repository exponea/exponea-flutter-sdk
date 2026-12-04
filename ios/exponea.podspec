#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint exponea.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'exponea'
  s.version          = '0.0.1'
  s.summary          = 'A new flutter plugin project.'
  s.description      = <<-DESC
A new flutter plugin project.
                       DESC
  s.homepage         = 'http://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'exponea/Sources/exponea/**/*.swift'
  s.dependency 'Flutter'
  # Keep equal to ExponeaSDK in exponea/Package.swift, to the exponea-ios-sdk package
  # reference of the notification extensions in example/ios/Runner.xcodeproj, and to the
  # :tag in example/ios/Podfile and the Podfile snippets in the docs.
  s.dependency 'ExponeaSDK', '5.2.0'
  s.dependency 'AnyCodable-FlightSchool', '~> 0.6.3'
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
