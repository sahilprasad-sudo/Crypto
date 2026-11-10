//
//  MiniChartView.swift
//  Crypto
//
//  Created by Sahil Prasad on 06/11/26.
//

import SwiftUI

struct MiniChartView: View {
    let prices: [Double]
    let isPositive: Bool
    @State private var animatedPercentage: CGFloat = 0.0
    
    init(prices: [Double]?, isPositive: Bool) {
        self.prices = prices ?? []
        self.isPositive = isPositive
    }
    
    private var minY: Double {
        prices.min() ?? 0
    }
    
    private var maxY: Double {
        prices.max() ?? 0
    }
    
    private var lineColor: Color {
        isPositive ? Color.green : Color.red
    }
    
    var body: some View {
        GeometryReader { geometry in
            if prices.count > 1 && maxY > minY {
                Path { path in
                    for index in prices.indices {
                        let xPosition = geometry.size.width / CGFloat(prices.count - 1) * CGFloat(index)
                        let yAxis = maxY - minY
                        let yPosition = (1 - CGFloat((prices[index] - minY) / yAxis)) * geometry.size.height
                        
                        if index == 0 {
                            path.move(to: CGPoint(x: xPosition, y: yPosition))
                        } else {
                            path.addLine(to: CGPoint(x: xPosition, y: yPosition))
                        }
                    }
                }
                .trim(from: 0, to: animatedPercentage)
                .stroke(lineColor, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                .shadow(color: lineColor.opacity(0.4), radius: 3, x: 0, y: 1)
            } else {
                // Flat fallback line
                Path { path in
                    path.move(to: CGPoint(x: 0, y: geometry.size.height / 2))
                    path.addLine(to: CGPoint(x: geometry.size.width, y: geometry.size.height / 2))
                }
                .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animatedPercentage = 1.0
            }
        }
    }
}

#Preview {
    MiniChartView(prices: [10, 15, 12, 18, 20, 25, 22, 28], isPositive: true)
        .frame(width: 60, height: 28)
}
