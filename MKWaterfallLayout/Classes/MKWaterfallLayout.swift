//
//  MKWaterfallLayout.swift
//  MKWaterfallLayout
//
//  Created by Fushanshui on 11/20/26.
//

import SwiftUI

// 自定义简单的瀑布流布局:没有实现懒加载缓存等.
public struct MKWaterfallLayout: Layout {

    /// 瀑布流的列数规则
    public enum ColumnRule: Sendable {
        /// 允许的最小列数,其余根据卡片允许的[最小宽度...最大宽度]计算应该显示的列数
        case minimum(Int)
        /// 固定列数，不随可用宽度改变
        case fixed(Int)
    }

    /// 卡片允许的宽度范围
    public struct WidthRange: Sendable {
        public init(minimum: CGFloat = 160, maximum: CGFloat = 300) {
            self.minimum = minimum
            self.maximum = maximum
        }

        /// 允许的最小宽度
        public var minimum: CGFloat = 160
        /// 允许的最大宽度
        public var maximum: CGFloat = 300
    }

    /// 卡片之间的间距
    public struct SpacingEdges: Sendable {
        public init(horizontal: CGFloat = 10, vertical: CGFloat = 10) {
            self.horizontal = horizontal
            self.vertical = vertical
        }

        /// 横向间距
        public var horizontal: CGFloat = 10
        /// 竖向间距
        public var vertical: CGFloat = 10
    }

    /// 瀑布流的列数规则
    let columnRule: ColumnRule
    /// 卡片允许的宽度范围
    let widthRange: WidthRange
    /// 卡片之间的间距
    let spacingEdges: SpacingEdges

    /// 创建 MKWaterfallLayout 的初始化方法
    /// - Parameters:
    ///   - columnRule: 瀑布流的列数规则
    ///   - widthRange: 卡片允许的宽度范围, 默认 minimum: 160, maximum: 300
    ///   - spacingEdges: 卡片之间的间距, 默认 卡片之间的间距: 10, vertical: 10
    public init(
        _ columnRule: ColumnRule = .minimum(2),
        widthRange: WidthRange = WidthRange(),
        spacingEdges: SpacingEdges = SpacingEdges()
    ) {
        // 列数至少为 1
        switch columnRule {
        case .minimum(let count), .fixed(let count):
            precondition(count >= 1, "列数必须至少为 1")
        }

        // 最小宽度必须是有限数值，并且大于 0
        precondition(
            widthRange.minimum.isFinite && widthRange.minimum > 0,
            "最小宽度必须是有限数值，并且大于 0"
        )

        // 最大宽度必须是有限数值，并且不小于最小宽度
        precondition(
            widthRange.maximum.isFinite && widthRange.maximum >= widthRange.minimum,
            "最大宽度必须是有限数值，并且不小于最小宽度"
        )

        // 横向间距允许为 0
        precondition(
            spacingEdges.horizontal.isFinite && spacingEdges.horizontal >= 0,
            "横向间距必须是有限数值，并且不小于 0"
        )

        // 竖向间距允许为 0
        precondition(
            spacingEdges.vertical.isFinite && spacingEdges.vertical >= 0,
            "竖向间距必须是有限数值，并且不小于 0"
        )

        self.columnRule = columnRule
        self.widthRange = widthRange
        self.spacingEdges = spacingEdges
    }

    /// 告诉父视图整个瀑布流需要多高
    /// - Parameters:
    ///   - proposal: 父容器提出的建议尺寸, 都是 CGFloat?，允许为 nil。`nil` 表示这一方向没有指定尺寸，不是 0，也不是无穷大。SwiftUI 的布局是父容器提出尺寸，子视图据此选择自己的尺寸。
    ///   - subviews: 需要布局的子视图集合
    ///   - cache: SwiftUI 提供的布局缓存参数。
    /// - Returns: 返回值 CGSize 则表示整个布局的宽度和高度。
    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        // 声明本次计算使用的容器宽度。
        let width: CGFloat
        // isFinite 要求这个宽度是有限数值，排除无穷大和 NaN。
        if let proposedWidth = proposal.width, proposedWidth.isFinite {
            width = max(0, proposedWidth)
        } else {
            let columns: Int
            switch columnRule {
            case .minimum(let count):
                columns = max(1, count)
            case .fixed(let count):
                columns = max(1, count)
            }
            let minimum = widthRange.minimum
            let spacing = spacingEdges.horizontal
            let ideal = CGFloat(columns) * minimum + CGFloat(columns - 1) * spacing
            width = ideal.isFinite ? ideal : minimum
        }

        let frames = itemFrames(width: width, subviews: subviews)

        return CGSize(width: width, height: frames.lazy.map(\.maxY).max() ?? 0)
    }

    /// 将卡片放到计算好的位置
    /// - Parameters:
    ///   - bounds: 整个瀑布流本次得到的布局区域，包含起点和大小。
    ///   - proposal: 父容器提出的建议尺寸
    ///   - subviews: 需要布局的子视图集合
    ///   - cache: SwiftUI 提供的布局缓存参数。
    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        // 重新计算卡片位置。
        // 注意: 这里使用的是 bounds.width，实际分配到的宽度。而前面的 sizeThatFits 使用的是父容器提出的建议宽度。
        let frames = itemFrames(width: bounds.width, subviews: subviews)
        for (index, subview) in subviews.enumerated() {
            let frame = frames[index]
            /*
             position: 把卡片的锚点放到哪里。
             frame 中的坐标，是 itemFrames 以 (0, 0) 为起点计算出来的相对位置。因此，需要加上布局区域的起点：
             - 实际 x = 布局区域起点 x + 卡片相对 x
             - 实际 y = 布局区域起点 y + 卡片相对 y
             例如：
             - bounds 起点 = (20, 30)
             - frame 起点 = (180, 110)
             卡片放置的位置就是：
             - (200, 140)
             不能假定 SwiftUI 传入的 bounds 永远从 (0, 0) 开始。

             anchor: .topLeading：让卡片的顶部起始角对准这个坐标。
             - 在你当前从左到右的界面中，就是卡片的左上角。
             - 如果改成 .center，相同的坐标就会表示卡片中心的位置，布局结果自然不同。

             proposal：放置时提供给卡片的建议尺寸。
             - width: frame.width
             - height: nil
             - 含义是: 按照这一列的宽度布局，高度由你自己决定。它和前面测量卡片时使用的尺寸建议保持一致。`place` 会提交位置和尺寸建议，具体尺寸仍由子视图的布局规则决定
             */
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                anchor: .topLeading,
                proposal: ProposedViewSize(width: frame.width, height: nil)
            )
        }
    }

    // 测量卡片，计算每张卡片的位置
    private func itemFrames(width: CGFloat, subviews: Subviews) -> [CGRect] {
        guard !subviews.isEmpty else { return [] }
        // 列数
        let columnCount: Int
        switch columnRule {
        case .minimum(let count):
            columnCount = max(1, self.columnCount(for: count, width: width))
        case .fixed(let count):
            columnCount = max(1, count)
        }

        // 横向间距
        let horizontalSpacing = columnCount > 1
            ? min(spacingEdges.horizontal, width / CGFloat(columnCount - 1))
            : 0
        // 竖向间距
        let verticalSpacing = spacingEdges.vertical

        // 扣除水平间距，再平均分配宽度
        let columnWidth = max(0, (width - CGFloat(columnCount - 1) * horizontalSpacing) / CGFloat(columnCount))

        /*
         记录每列下一张卡片的起始 y 坐标
         两列时：
         - columnNextY = [0, 0]
         它表示：
         - columnNextY[0] // 第 0 列下一张卡片的起始 y
         - columnNextY[1] // 第 1 列下一张卡片的起始 y
         */
        var columnNextY = Array(repeating: CGFloat.zero, count: min(columnCount, subviews.count))

        // 按子视图顺序记录每张卡片的 frame
        var frames: [CGRect] = []
        frames.reserveCapacity(subviews.count)

        // 遍历卡片
        for subview in subviews {
            // 找到下一张卡片起点最低的一列: 这是“寻找下一张卡片放在哪列”的逻辑。
            // columnNextY[$0] < columnNextY[$1]: 比较两个下标对应的下一张卡片起点，选择起点更靠上的那一列。
            let column = columnNextY.indices.min { columnNextY[$0] < columnNextY[$1] } ?? 0

            // 给定卡片宽度，让卡片自己计算高度
            // 这相当于询问当前 View：给你一列的宽度，你需要多高？
            // SwiftUI 会根据 View 内部的布局计算尺寸，返回一个 CGSize。
            let size = subview.sizeThatFits(
                ProposedViewSize(
                    width: columnWidth,
                    height: nil
                )
            )

            let frame = CGRect(x: CGFloat(column) * (columnWidth + horizontalSpacing),
                               y: columnNextY[column],
                               width: columnWidth,
                               height: size.height.isFinite ? max(0, size.height) : 0)
            frames.append(frame)

            // 更新这一列下一张卡片的起始位置
            columnNextY[column] = frame.maxY + verticalSpacing
        }
        return frames
    }

    /// 根据宽度获取列数
    fileprivate func columnCount(for minimumColumnCount: Int, width: CGFloat) -> Int {

        // 最小宽度
        let minimum = widthRange.minimum
        // 最大宽度
        let maximum = widthRange.maximum
        // 列间距
        let spacing = spacingEdges.horizontal

        // 几何探测可能给出无穷宽度，极小的列宽也可能使商超出 Int 范围。
        guard width.isFinite, width > 0 else { return minimumColumnCount }
        func columns(_ itemWidth: CGFloat, rounding: FloatingPointRoundingRule) -> Int {
            let ratio = (width + spacing) / (itemWidth + spacing)
            return max(1, Int(exactly: ratio.rounded(rounding)) ?? minimumColumnCount)
        }
        let maxColumns = columns(minimum, rounding: .down)
        let requiredColumns = columns(maximum, rounding: .up)

        // 优先使用较少的列，让卡片更大
        let columnCount = max(minimumColumnCount, min(requiredColumns, maxColumns))

        return columnCount
    }

    /// 返回指定列数的布局副本
    fileprivate func waterfallLayout(_ columnCount: Int) -> MKWaterfallLayout {
        MKWaterfallLayout(
            .fixed(max(1, columnCount)),
            widthRange: widthRange,
            spacingEdges: spacingEdges
        )
    }
}

extension MKWaterfallLayout {
    public enum ReflowAnimation: Sendable {
        case none
        case fade
        case move
    }

    @MainActor
    public func animated<Content: View>(
        _ style: ReflowAnimation = .move,
        @ViewBuilder content: () -> Content
    ) -> some View {
        MKAnimatedWaterfallContent(
            layout: self,
            style: style,
            content: content()
        )
    }
}

private struct MKAnimatedWaterfallContent<Content>: View where Content: View {
    let layout: MKWaterfallLayout
    let style: MKWaterfallLayout.ReflowAnimation
    let content: Content

    @State private var columnCount: Int? = nil

    var body: some View {
        animatedContent
            .onGeometryChange(for: Int.self) { [layout] proxy in    // 当布局改变时执行
                let result: Int
                switch layout.columnRule {
                case .minimum(let count):
                    result =  layout.columnCount(for: count, width: proxy.size.width)
                case .fixed(let count):
                    result = count
                }
                return result
            } action: { newColumns in   // 当上面那个闭包(transform)被执行并且返回的 count 的与上一次返回的 count 不一致时才执行 action
                if columnCount == nil {
                    // 首次取得列数时，不播放动画
                    var transaction = Transaction()
                    transaction.disablesAnimations = true
                    withTransaction(transaction) {
                        columnCount = newColumns
                    }
                } else {
                    columnCount = newColumns
                }
            }
    }

    @ViewBuilder
    private var animatedContent: some View {
        switch style {
        case .none:
            grid
        case .move:
            grid.animation(
                .easeInOut(duration: 0.5),
                value: columnCount
            )
        case .fade:
            let duration = 0.3
            ZStack(alignment: .topLeading) {
                grid.id(columnCount)
                    .transition(
                        .asymmetric(
                            insertion: .opacity.animation(
                                .easeInOut(duration: duration)
                                .delay(duration - 0.1)
                            ),
                            removal: .opacity.animation(
                                .easeInOut(duration: duration)
                            )
                        )
                    )
            }
            .animation(
                .easeInOut(duration: duration * 2),
                value: columnCount
            )
        }
    }

    private var grid: some View {
        let currentLayout = columnCount.map {
            layout.waterfallLayout($0)
        } ?? layout

        return currentLayout {
            content
        }
    }
}
