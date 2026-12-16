# MKWaterfallLayout

支持自适应列宽和列数变化动画的 SwiftUI 瀑布流。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

## 运行示例

用 Xcode 打开 [示例工程](Example/MKWaterfallLayoutExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。工程通过相对路径引用本地包。[查看完整示例](Example/MKWaterfallLayoutExample.swift)。

旋转设备或调整窗口宽度观察列数变化。固定列数用 .fixed(2)，动画支持 .move、.fade、.none。列数至少为 1，列宽为正，间距非负。布局会测量全部子视图，大列表应分页并评估内存使用。

## Swift Package Manager

本地开发时在 Xcode 中选择 File → Add Package Dependencies → Add Local，选择本仓库根目录并勾选 `MKWaterfallLayout`。使用远程版本时，添加以下依赖，并在目标的 dependencies 中添加 `.product(name: "MKWaterfallLayout", package: "MKWaterfallLayout")`。

```swift
.package(url: "https://github.com/Fushanshui-j/MKWaterfallLayout.git", from: "1.0.0")
```

## CocoaPods

在 Podfile 的应用 target 内添加以下一行，按实际目录调整路径，再运行 `pod install` 并打开生成的 workspace。

```ruby
pod 'MKWaterfallLayout', :path => '../MKWaterfallLayout'
# 使用远程版本时，可将上面一行替换成下面一行
# pod 'MKWaterfallLayout', :git => 'https://github.com/Fushanshui-j/MKWaterfallLayout.git', :tag => '1.0.0'
```

依赖情况：仅使用系统框架。

## 使用片段

```swift
import MKWaterfallLayout

ScrollView {
    MKWaterfallLayout(.minimum(2), widthRange: .init(minimum: 130, maximum: 220))
        .animated(.move) {
            ForEach(0..<40, id: \.self) { index in
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.indigo.opacity(0.35 + Double(index % 5) * 0.12))
                    .frame(height: CGFloat(80 + (index * 47) % 145))
                    .overlay { Text("\(index + 1)").font(.title2.bold()) }
            }
        }
        .padding()
}
```

## 作者

[Fushanshui](https://github.com/Fushanshui-j)

## 许可

见 [LICENSE](LICENSE)。
