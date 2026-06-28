Pod::Spec.new do |s|
  s.name         = 'MicroAppRuntime'
  s.version      = '1.0.0'
  s.summary      = 'MicroApp Runtime Engine for iOS - WXML rendering, JS execution'
  s.description  = <<-DESC
    A complete mini-program runtime engine for iOS that supports WXML rendering,
    WXSS styling, and JavaScript execution. Provides seamless mini-program experience
    with native iOS performance.
    
    Features:
    - Full WXML parser with AST generation
    - Virtual DOM with diff algorithm
    - Component mapping to UIKit views
    - WXSS style parser with Flexbox support
    - Data binding with expression evaluation
    - Event dispatcher system
    - JavaScriptCore JS engine integration
    - Complete API implementation (Storage, UI, Navigation, Network, System)
  DESC
  s.homepage     = 'https://github.com/your-org/microapp-runtime-ios'
  s.license      = { :type => 'MIT', :file => 'LICENSE' }
  s.author       = { 'Author' => 'author@example.com' }
  s.platform     = :ios, '14.0'
  s.source       = { :git => 'https://github.com/your-org/microapp-runtime-ios.git', :tag => s.version.to_s }
  s.source_files = 'Sources/**/*.{swift,h,m}'
  s.resources    = 'Resources/**/*.json'
  s.swift_version = '5.0'
  
  s.frameworks = 'UIKit', 'JavaScriptCore'
  
  s.dependency 'Masonry', '~> 1.1'
  
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'SWIFT_VERSION' => '5.0'
  }
end
