# MKWaterfallLayout

支持自适应列宽和列数变化动画的 SwiftUI 瀑布流。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

## 运行示例

克隆仓库后，在 Xcode 打开 [MKWaterfallLayoutExample.xcodeproj](Example/MKWaterfallLayoutExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。示例直接引用本地 Package，可在 [示例源码](Example/MKWaterfallLayoutExample.swift) 中查看完整实现。

纯 SwiftUI 演示。切换固定列数和自适应模式，比较重排动画。下方为相同内容的两列与三列布局。

<img src="Docs/MKWaterfallLayout1.jpg" width="275" alt="MKWaterfallLayout 示例">
<img src="Docs/MKWaterfallLayout2.jpg" width="275" alt="MKWaterfallLayout 另一种显示状态">

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKWaterfallLayout.git`，选择分支 `main`，将 `MKWaterfallLayout` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKWaterfallLayout.git", branch: "main")

// target.dependencies
.product(name: "MKWaterfallLayout", package: "MKWaterfallLayout")
```

### CocoaPods

```ruby
pod 'MKWaterfallLayout', :git => 'https://github.com/Fushanshui-j/MKWaterfallLayout.git', :branch => 'main'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## SwiftUI 用法

```swift
import SwiftUI
import MKWaterfallLayout

struct MKGrid: View {
    var body: some View {
        ScrollView {
            MKWaterfallLayout(
                .minimum(2),
                widthRange: .init(minimum: 130, maximum: 220),
                spacingEdges: .init(horizontal: 12, vertical: 12)
            ).animated(.move) {
                ForEach(0..<40, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.indigo)
                        .frame(height: CGFloat(90 + index * 41 % 130))
                }
            }
        }
    }
}
```

- `.minimum(2)` 根据容器宽度和期望列宽调整列数，`.fixed(3)` 锁定三列。可用空间不足时，最小列数优先，实际列宽可能超出期望范围。
- `.animated(.move)`、`.animated(.fade)` 和 `.animated(.none)` 控制列数变化时的动画。也可直接用布局的尾随闭包。
- 列数至少为 1，列宽必须为正且上限不小于下限，间距非负。此布局测量全部子视图，长列表请分页。

## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)
