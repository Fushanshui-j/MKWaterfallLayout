//  MKWaterfallLayoutExample.swift
//  Created by Fushanshui

import SwiftUI
import UIKit
import MKWaterfallLayout

@main
struct MKWaterfallLayoutExample: App {
    var body: some Scene {
        WindowGroup { MKDemoView() }
    }
}

struct MKDemoView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("MKWaterfallLayout").font(.headline)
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
        }
    }
}
