//
//  CoinDetailView.swift
//  Crypto
//
//  Created by Sahil Prasad on 06/11/26.
//

import SwiftUI

struct CoinDetailView: View {
    let coin: CoinModel
    @EnvironmentObject private var viewModel: HomeViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedPrice: Double? = nil
    @State private var dragLocationX: CGFloat? = nil
    @State private var chartAnimated: Bool = false
    @State private var starBounced: Bool = false
    
    private var isPositive: Bool {
        (coin.priceChangePercentage24H ?? 0) >= 0.0
    }
    
    private var chartColor: Color {
        isPositive ? Color.green : Color.red
    }
    
    private var isFavorite: Bool {
        viewModel.isFavorite(coin: coin)
    }
    
    private var displayPrice: Double {
        selectedPrice ?? coin.currentPrice
    }
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Headline Price & 24h Change
                headerSection
                
                // Interactive 7-Day Chart
                interactiveChartSection
                
                // Key Metrics Grid
                metricsSection
                
                // Additional Info / CoinGecko Link
                footerSection
            }
            .padding()
        }
        .background(Color.background.ignoresSafeArea())
        .navigationTitle(coin.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 12) {
                    ShareLink(
                        item: "Check out \(coin.name) (\(coin.symbol.uppercased())) at \(coin.currentPrice.upto6Decimal()) on Krypto!",
                        subject: Text("\(coin.name) Live Price")
                    ) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundStyle(Color.accent)
                    }
                    
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) {
                            starBounced = true
                            viewModel.toggleFavorite(coin: coin)
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            starBounced = false
                        }
                    } label: {
                        Image(systemName: isFavorite ? "star.fill" : "star")
                            .font(.body)
                            .foregroundStyle(isFavorite ? Color.yellow : Color.secondary)
                            .scaleEffect(starBounced ? 1.4 : 1.0)
                    }
                }
            }
        }
    }
}

extension CoinDetailView {
    
    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                AsyncImage(url: URL(string: coin.image)) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFit()
                    } else {
                        Circle().fill(Color.secondary.opacity(0.2))
                    }
                }
                .frame(width: 44, height: 44)
                .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(coin.name)
                        .font(.title2)
                        .bold()
                        .foregroundStyle(Color.accent)
                    
                    Text(coin.symbol.uppercased())
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.secondaryText)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(displayPrice.upto6Decimal())
                        .font(.title2)
                        .bold()
                        .foregroundStyle(Color.accent)
                        .contentTransition(.numericText())
                    
                    Text(coin.priceChangePercentage24H?.percentageToString() ?? "0.00%")
                        .font(.caption)
                        .bold()
                        .foregroundStyle(isPositive ? Color.green : Color.red)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.background)
                    .shadow(color: Color.accent.opacity(0.08), radius: 8, x: 0, y: 4)
            )
        }
    }
    
    // MARK: - Interactive Chart
    private var interactiveChartSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("7-Day Price Trend")
                    .font(.headline)
                    .foregroundStyle(Color.accent)
                
                Spacer()
                
                if selectedPrice != nil {
                    Text("Scrubbing Price")
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.accent.opacity(0.1))
                        .clipShape(Capsule())
                        .foregroundStyle(Color.accent)
                } else {
                    Text("Drag across to scrub")
                        .font(.caption2)
                        .foregroundStyle(Color.secondaryText)
                }
            }
            
            let prices = coin.sparklineIn7D?.price ?? []
            let minY = prices.min() ?? 0
            let maxY = prices.max() ?? 0
            let yRange = max(maxY - minY, 0.0001)
            
            GeometryReader { geometry in
                let width = max(geometry.size.width, 1.0)
                let height = max(geometry.size.height, 1.0)
                
                ZStack(alignment: .topLeading) {
                    // Gradient Fill under curve
                    if prices.count > 1 {
                        Path { path in
                            for index in prices.indices {
                                let x = width / CGFloat(prices.count - 1) * CGFloat(index)
                                let y = (1 - CGFloat((prices[index] - minY) / yRange)) * height
                                if index == 0 {
                                    path.move(to: CGPoint(x: x, y: y))
                                } else {
                                    path.addLine(to: CGPoint(x: x, y: y))
                                }
                            }
                            path.addLine(to: CGPoint(x: width, y: height))
                            path.addLine(to: CGPoint(x: 0, y: height))
                            path.closeSubpath()
                        }
                        .fill(
                            LinearGradient(
                                colors: [chartColor.opacity(0.3), chartColor.opacity(0.01)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        
                        // Stroke Line
                        Path { path in
                            for index in prices.indices {
                                let x = width / CGFloat(prices.count - 1) * CGFloat(index)
                                let y = (1 - CGFloat((prices[index] - minY) / yRange)) * height
                                if index == 0 {
                                    path.move(to: CGPoint(x: x, y: y))
                                } else {
                                    path.addLine(to: CGPoint(x: x, y: y))
                                }
                            }
                        }
                        .trim(from: 0, to: chartAnimated ? 1.0 : 0.0)
                        .stroke(chartColor, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                        .shadow(color: chartColor.opacity(0.4), radius: 6, x: 0, y: 3)
                    }
                    
                    // Scrubbing Indicator Bar & Touch Dot
                    if let dragX = dragLocationX, prices.count > 1 {
                        let clampedX = min(max(dragX, 0), width)
                        let fraction = clampedX / width
                        if !fraction.isNaN && !fraction.isInfinite {
                            let index = min(max(Int(fraction * CGFloat(prices.count - 1)), 0), prices.count - 1)
                            let currentPriceAtScrub = prices[index]
                            let indicatorY = (1 - CGFloat((currentPriceAtScrub - minY) / yRange)) * height
                            
                            // Vertical guideline
                            Rectangle()
                                .fill(Color.secondary.opacity(0.4))
                                .frame(width: 1.5, height: height)
                                .position(x: clampedX, y: height / 2)
                            
                            // Dot on line
                            Circle()
                                .fill(chartColor)
                                .frame(width: 12, height: 12)
                                .overlay(
                                    Circle().stroke(Color.background, lineWidth: 2)
                                )
                                .position(x: clampedX, y: indicatorY)
                        }
                    }
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            guard prices.count > 1, width > 0 else { return }
                            let clampedX = min(max(value.location.x, 0), width)
                            dragLocationX = clampedX
                            let fraction = clampedX / width
                            guard !fraction.isNaN && !fraction.isInfinite else { return }
                            let index = min(max(Int(fraction * CGFloat(prices.count - 1)), 0), prices.count - 1)
                            let newPrice = prices[index]
                            if selectedPrice != newPrice {
                                selectedPrice = newPrice
                                HapticManager.impact(style: .light)
                            }
                        }
                        .onEnded { _ in
                            withAnimation(.spring()) {
                                dragLocationX = nil
                                selectedPrice = nil
                            }
                        }
                )
            }
            .frame(height: 200)
            .padding(.vertical, 8)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.0)) {
                    chartAnimated = true
                }
            }
            
            // Min & Max Price Labels
            HStack {
                Text("Low: \(minY.upto2Decimal())")
                    .font(.caption2)
                    .foregroundStyle(Color.secondaryText)
                
                Spacer()
                
                Text("High: \(maxY.upto2Decimal())")
                    .font(.caption2)
                    .foregroundStyle(Color.secondaryText)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.background)
                .shadow(color: Color.accent.opacity(0.08), radius: 8, x: 0, y: 4)
        )
    }
    
    // MARK: - Metrics Grid
    private var metricsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Market Statistics")
                .font(.headline)
                .foregroundStyle(Color.accent)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                metricCard(
                    title: "Market Cap",
                    value: (coin.marketCap ?? 0).formattedWithAbbreviations(),
                    icon: "chart.pie.fill",
                    color: .blue
                )
                
                metricCard(
                    title: "Rank",
                    value: "#\(coin.rank)",
                    icon: "number",
                    color: .orange
                )
                
                metricCard(
                    title: "24h High",
                    value: (coin.high24H ?? 0).upto6Decimal(),
                    icon: "arrow.up.right",
                    color: .green
                )
                
                metricCard(
                    title: "24h Low",
                    value: (coin.low24H ?? 0).upto6Decimal(),
                    icon: "arrow.down.right",
                    color: .red
                )
                
                metricCard(
                    title: "Total Volume",
                    value: (coin.totalVolume ?? 0).formattedWithAbbreviations(),
                    icon: "waveform.path.ecg",
                    color: .purple
                )
                
                metricCard(
                    title: "All-Time High",
                    value: (coin.ath ?? 0).upto6Decimal(),
                    icon: "crown.fill",
                    color: .yellow
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.background)
                .shadow(color: Color.accent.opacity(0.08), radius: 8, x: 0, y: 4)
        )
    }
    
    private func metricCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundStyle(color)
                
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Color.secondaryText)
            }
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundStyle(Color.accent)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.secondary.opacity(0.08))
        )
    }
    
    // MARK: - Footer
    private var footerSection: some View {
        HStack {
            if let lastUpdated = coin.lastUpdated {
                Text("Last updated: \(lastUpdated.prefix(10))")
                    .font(.caption2)
                    .foregroundStyle(Color.secondaryText)
            }
            
            Spacer()
            
            if let url = URL(string: "https://www.coingecko.com/en/coins/\(coin.id)") {
                Link(destination: url) {
                    HStack(spacing: 4) {
                        Text("View on CoinGecko")
                        Image(systemName: "arrow.up.right")
                    }
                    .font(.caption2)
                    .foregroundStyle(Color.accent)
                }
            }
        }
        .padding(.horizontal, 4)
    }
}

#Preview {
    NavigationStack {
        CoinDetailView(coin: CoinModel(
            id: "bitcoin",
            symbol: "btc",
            name: "Bitcoin",
            image: "https://assets.coingecko.com/coins/images/1/large/bitcoin.png",
            currentPrice: 61408,
            marketCap: 1141731099010,
            marketCapRank: 1,
            fullyDilutedValuation: 1285385611303,
            totalVolume: 67190952980,
            high24H: 61712,
            low24H: 56220,
            priceChange24H: 3952.64,
            priceChangePercentage24H: 6.87944,
            marketCapChange24H: 72110681879,
            marketCapChangePercentage24H: 6.74171,
            circulatingSupply: 18653043,
            totalSupply: 21000000,
            maxSupply: 21000000,
            ath: 61712,
            athChangePercentage: -0.97589,
            athDate: "2021-03-13T20:49:26.606Z",
            atl: 67.81,
            atlChangePercentage: 90020.24075,
            atlDate: "2013-07-06T00:00:00.000Z",
            lastUpdated: "2021-03-13T23:18:10.268Z",
            sparklineIn7D: CoinModel.SparklineIn7D(price: [54000, 55000, 54500, 56000, 58000, 60000, 61408]),
            priceChangePercentage24HInCurrency: 3952.64,
            currentHoldings: 1.5
        ))
        .environmentObject(HomeViewModel())
    }
}
