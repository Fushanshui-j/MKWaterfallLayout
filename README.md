# MKWaterfallLayout

支持自适应列宽和列数变化动画的 SwiftUI 瀑布流。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

[集成](#集成) · [快速开始](#快速开始) · [公开接口](#公开接口) · [运行示例](#运行示例) · [常见问题](#常见问题)

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKWaterfallLayout.git`，选择分支 `master`，将 `MKWaterfallLayout` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKWaterfallLayout.git", branch: "master")

// target.dependencies
.product(name: "MKWaterfallLayout", package: "MKWaterfallLayout")
```

### CocoaPods

```ruby
pod 'MKWaterfallLayout', :git => 'https://github.com/Fushanshui-j/MKWaterfallLayout.git', :branch => 'master'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## 快速开始

把下面这段放进页面里就能看到效果。完整交互见 [示例源码](Example/MKWaterfallLayout/MKWaterfallLayoutExample.swift)。

```swift
import SwiftUI
import MKWaterfallLayout

struct Grid: View {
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

## 公开接口

### 案例演练 · 从手机两列切换到大屏自适应

1. 选「无动画」和「2 列」。观察相邻卡片高度不同时，下一张卡片如何填到较短的一列。
2. 切换到「3 列」和「4 列」。固定列数下调整「间距」，观察同样的可用宽度如何分给卡片和列间空白。
3. 选择「移动」，在两列和三列间切换。再选择「淡入淡出」重复相同操作，比较卡片移动和整组过渡。
4. 选「自适应」，旋转设备或改变 iPad 窗口宽度。示例最少两列，期望列宽为 130 到 220 pt。窗口宽度变化但列数没变时，无法观察到列数切换动画。

**如何选参数**　固定三列的相册使用 `.fixed(3)`。作品列表可以使用 `.minimum(2)` 和 `widthRange: .init(minimum: 160, maximum: 300)`。图片异步加载时，先用服务端宽高比为占位图预留空间，避免图片到达后整列跳动。

### SwiftUI 用法

```swift
import SwiftUI
import MKWaterfallLayout

struct Grid: View {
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

## 运行示例

克隆仓库后，在 Xcode 打开 [MKWaterfallLayoutExample.xcodeproj](Example/MKWaterfallLayoutExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。示例工程已配置好组件依赖，可在 [示例源码](Example/MKWaterfallLayout/MKWaterfallLayout/MKWaterfallLayoutExample.swift) 中查看完整实现。

纯 SwiftUI 演示。切换固定列数和自适应模式，比较重排动画。下方为相同内容的两列与三列布局。

<img src="Docs/MKWaterfallLayout1.jpg" width="275" alt="MKWaterfallLayout 示例">
<img src="Docs/MKWaterfallLayout2.jpg" width="275" alt="MKWaterfallLayout 另一种显示状态">

CocoaPods 示例打开 `Example/MKWaterfallLayout.xcworkspace`。Swift Package Manager 示例打开 `Example/MKWaterfallLayoutExample.xcodeproj`。

## 常见问题

示例默认使用本地路径集成。改到业务工程时，按上面的集成方式选择 Swift Package Manager 或 CocoaPods，两种方式不要同时引入同一组件。

## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)
