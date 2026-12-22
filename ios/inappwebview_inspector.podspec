Pod::Spec.new do |s|
  s.name             = 'inappwebview_inspector'
  s.version          = '1.2.0'
  s.summary          = 'iOS pointer barrier platform view for inappwebview_inspector.'
  s.description      = <<-DESC
Provides a transparent native UIView platform view on iOS so floating WebView
Inspector overlays intercept touches and scroll gestures above underlying
WKWebView instances without restricting package platform support.
                       DESC
  s.homepage         = 'https://github.com/baccusf/inappwebview_inspector'
  s.license          = { :type => 'MIT', :file => '../LICENSE' }
  s.author           = { 'SeungHo Choi' => 'baccusf@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'inappwebview_inspector/Sources/inappwebview_inspector/**/*.swift'
  s.dependency 'Flutter'
  s.platform         = :ios, '12.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version    = '5.0'
  s.resource_bundles = {
    'inappwebview_inspector_privacy' => [
      'inappwebview_inspector/Sources/inappwebview_inspector/PrivacyInfo.xcprivacy'
    ]
  }
end
