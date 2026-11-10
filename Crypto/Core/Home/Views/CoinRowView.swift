//
//  CoinRowView.swift
//  Crypto
//
//  Created by Sahil Prasad on 05/11/26.
//

import SwiftUI

struct CoinRowView: View {
    let coin: CoinModel
    @EnvironmentObject private var viewModel: HomeViewModel
    @State private var starIsAnimating = false
    
    private var isPositive: Bool {
        (coin.priceChangePercentage24H ?? 0) >= 0.0
    }
    
    private var isFavorite: Bool {
        viewModel.isFavorite(coin: coin)
    }
    
    var body: some View {
        HStack(spacing: 8) {
            // Favorite Button with bounce animation
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    starIsAnimating = true
                    viewModel.toggleFavorite(coin: coin)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    starIsAnimating = false
                }
            } label: {
                Image(systemName: isFavorite ? "star.fill" : "star")
                    .font(.caption)
                    .foregroundStyle(isFavorite ? Color.yellow : Color.secondary.opacity(0.4))
                    .scaleEffect(starIsAnimating ? 1.35 : 1.0)
                    .frame(width: 22, height: 22)
            }
            .buttonStyle(.plain)
            
            // Left: Rank & Coin Logo & Symbol
            leftSide
            
            Spacer(minLength: 4)
            
            // Center: Mini Sparkline
            MiniChartView(prices: coin.sparklineIn7D?.price, isPositive: isPositive)
                .frame(width: 55, height: 26)
                .padding(.horizontal, 4)
            
            Spacer(minLength: 4)
            
            // Right: Price & 24h %
            rightSide
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.background.opacity(0.6))
        )
        .contentShape(Rectangle())
        .contextMenu {
            Button {
                viewModel.toggleFavorite(coin: coin)
            } label: {
                Label(
                    isFavorite ? "Remove from Watchlist" : "Add to Watchlist",
                    systemImage: isFavorite ? "star.slash" : "star"
                )
            }
        }
    }
}

extension CoinRowView {
    private var leftSide: some View {
        HStack(spacing: 8) {
            Text("\(coin.rank)")
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(Color.secondaryText)
                .frame(minWidth: 18, alignment: .leading)
            
            // Coin Image with AsyncImage
            AsyncImage(url: URL(string: coin.image)) { phase in
                switch phase {
                case .empty:
                    Circle()
                        .fill(Color.secondary.opacity(0.15))
                        .frame(width: 30, height: 30)
                        .overlay(
                            ProgressView()
                                .scaleEffect(0.6)
                        )
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: 30, height: 30)
                        .clipShape(Circle())
                case .failure:
                    Circle()
                        .fill(Color.secondary.opacity(0.2))
                        .frame(width: 30, height: 30)
                        .overlay(
                            Text(String(coin.symbol.prefix(1)).uppercased())
                                .font(.caption2)
                                .bold()
                                .foregroundStyle(Color.accent)
                        )
                @unknown default:
                    EmptyView()
                }
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(coin.symbol.uppercased())
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(Color.accent)
                
                Text(coin.name)
                    .font(.caption2)
                    .foregroundStyle(Color.secondaryText)
                    .lineLimit(1)
            }
            .frame(maxWidth: 80, alignment: .leading)
        }
    }
    
    private var rightSide: some View {
        VStack(alignment: .trailing, spacing: 3) {
            Text(coin.currentPrice.upto6Decimal())
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundStyle(Color.accent)
            
            Text(coin.priceChangePercentage24H?.percentageToString() ?? "0.00%")
                .font(.caption2)
                .fontWeight(.bold)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(isPositive ? Color.green.opacity(0.15) : Color.red.opacity(0.15))
                )
                .foregroundStyle(isPositive ? Color.green : Color.red)
        }
        .frame(minWidth: 80, alignment: .trailing)
    }
}

#Preview {
    CoinRowView(coin: CoinModel(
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
        sparklineIn7D: CoinModel.SparklineIn7D(price: [60000, 60500, 59800, 61200, 61408]),
        priceChangePercentage24HInCurrency: 3952.64,
        currentHoldings: 1.5
    ))
    .environmentObject(HomeViewModel())
    .padding()
}
