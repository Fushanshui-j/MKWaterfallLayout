Pod::Spec.new do |s|
  s.name = 'WaterfallLayout'
  s.version = '1.0.0'
  s.summary = '支持自适应列宽和列数变化动画的 SwiftUI 瀑布流。'
  s.homepage = 'https://github.com/Fushanshui-j/WaterfallLayout'
  s.author = 'Fushanshui'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Fushanshui-j/WaterfallLayout.git', :tag => s.version.to_s }
  s.ios.deployment_target = '16.0'
  s.swift_version = '6.0'
  s.source_files = 'Sources/WaterfallLayout/**/*.swift'
end
