//  Created by Fushanshui

import SwiftUI
import MKWaterfallLayout

@main
struct MKWaterfallLayoutExample: App {
    var body: some Scene { WindowGroup { MKGallery() } }
}

private struct MKGallery: View {
    @State private var columns = 2
    @State private var animation = 1
    @State private var gap = 12.0
    private let items: [(String, String, Color, Color)] = [
        ("日落", "sunset.fill", .orange, .pink),
        ("远山", "mountain.2.fill", .mint, .teal),
        ("星夜", "moon.stars.fill", .indigo, .purple),
        ("海风", "wind", .cyan, .blue),
        ("森林", "leaf.fill", .green, .teal),
        ("晴空", "cloud.sun.fill", .blue, .indigo)
    ]

    private var style: MKWaterfallLayout.MKReflowAnimation {
        switch animation {
        case 1: .move
        case 2: .fade
        default: .none
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("列数", selection: $columns) {
                    Text("自适应").tag(0)
                    ForEach(2...4, id: \.self) { Text("\($0) 列").tag($0) }
                }
                Picker("动画", selection: $animation) {
                    Text("无动画").tag(0)
                    Text("移动").tag(1)
                    Text("淡入淡出").tag(2)
                }
                HStack {
                    Text("间距").font(.subheadline)
                    Slider(value: $gap, in: 4...24, step: 1)
                    Text("\(Int(gap)) pt").monospacedDigit().font(.subheadline)
                }
                ScrollView {
                    MKWaterfallLayout(
                        columns == 0 ? .minimum(2) : .fixed(columns),
                        widthRange: .init(minimum: 130, maximum: 220),
                        spacingEdges: .init(horizontal: gap, vertical: gap)
                    ).animated(style) {
                        ForEach(0..<36, id: \.self) { index in
                            card(index)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .pickerStyle(.segmented)
            .tint(.indigo)
            .navigationTitle("MKWaterfallLayout")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func card(_ index: Int) -> some View {
        let item = items[index % items.count]
        return RoundedRectangle(cornerRadius: 18)
            .fill(LinearGradient(colors: [item.2, item.3], startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(height: CGFloat(128 + (index * 63 + 42) % 120))
            .overlay {
                Image(systemName: item.1).font(.system(size: columns == 4 ? 28 : 44))
            }
            .overlay(alignment: .bottomLeading) {
                Text(String(format: "%02d", index + 1) + (columns == 4 ? "" : "  " + item.0))
                    .font(.caption.bold()).padding(12)
            }
            .foregroundStyle(.white)
    }
}
