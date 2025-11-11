#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint flutter_local_notification_plus.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'flutter_local_notification_plus'
  s.version          = '0.0.2'
  s.summary          = 'Enhanced local notifications with rich media, actions, and scheduling for Flutter'
  s.description      = <<-DESC
Enhanced local notifications with rich media, actions, and scheduling for Flutter.
Supports iOS, Android, macOS, Windows, Linux, and Web.
                       DESC
  s.homepage         = 'https://github.com/Dhia-Bechattaoui/flutter_local_notification_plus'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'flutter_local_notification_plus/Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '12.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end

