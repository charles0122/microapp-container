Pod::Spec.new do |s|
  s.name         = 'MicroAppSDK'
  s.version      = '1.0.0'
  s.summary      = 'MicroApp Container SDK for iOS'
  s.description  = <<-DESC
    MicroAppSDK 是一个用于在 iOS 应用中集成小程序运行能力的开发工具包。
    它提供了完整的小程序容器实现，包括运行时引擎、API桥接、组件系统等。
    
    特性:
    - 完整的小程序容器实现
    - 标准小程序 API 支持
    - 灵活的组件系统
    - 高效的包管理
    - 完善的存储管理
    - 性能追踪与日志
  DESC
  
  s.homepage     = 'https://github.com/your-org/microapp-container'
  s.license      = { :type => 'MIT', :file => 'LICENSE' }
  s.author       = { 'Author' => 'author@example.com' }
  s.platform     = :ios, '14.0'
  s.source       = { :git => 'https://github.com/your-org/microapp-container.git', :tag => s.version.to_s }
  s.source_files = 'MicroAppSDK/Sources/**/*.{swift,h,m}'
  s.swift_version = '5.0'
  
  s.dependency 'Masonry', '~> 1.1'
  
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'SWIFT_OBJC_BRIDGING_HEADER' => ''
  }
  
  s.user_target_xcconfig = {
    'APPLICATION_EXTENSION_API_ONLY' => 'NO'
  }
end
