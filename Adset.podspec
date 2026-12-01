# 正式分发配置；配套 Framework 与资源在正式发包时更新。
Pod::Spec.new do |s|
  s.name = 'Adset'
  s.version = '8.0.0.0'
  s.summary = 'Adset iOS SDK binary distribution'
  s.homepage = 'https://github.com/OSETSDK/Adset'
  s.license = { :type => 'Commercial', :text => 'Adset SDK.' }
  s.author = 'Adset'
  s.source = { :git => 'https://github.com/OSETSDK/Adset.git', :tag => 'Adset-' + s.version.to_s }
  s.platform = :ios, '13.0'
  s.static_framework = true
  s.module_name = 'Adset'
  s.vendored_frameworks = 'AdsetFrameworkDemo/Frameworks/Adset.xcframework'
  s.resources = 'AdsetFrameworkDemo/OSETSDK.bundle'
  s.frameworks = 'Foundation', 'UIKit', 'WebKit', 'AVFoundation', 'CoreMotion',
                 'CoreLocation', 'CoreTelephony', 'CoreGraphics', 'CoreFoundation',
                 'QuartzCore', 'ImageIO', 'SystemConfiguration', 'AdSupport',
                 'Security', 'StoreKit', 'Network', 'CFNetwork'
  s.weak_frameworks = 'AppTrackingTransparency'
  s.libraries = 'sqlite3', 'z'
  s.user_target_xcconfig = {
    'OTHER_LDFLAGS' => '$(inherited) -ObjC',
    'LIBRARY_SEARCH_PATHS' => '$(inherited) $(TOOLCHAIN_DIR)/usr/lib/swift/$(PLATFORM_NAME) $(SDKROOT)/usr/lib/swift'
  }
end
