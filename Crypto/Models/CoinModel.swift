//
//  CoinModel.swift
//  Crypto
//
//  Created by Sahil Prasad on 05/11/26.
//

import Foundation

struct CoinModel: Identifiable, Codable, Hashable {
    let id, symbol, name: String
    let image: String
    let currentPrice: Double
    let marketCap, marketCapRank, fullyDilutedValuation: Double?
    let totalVolume, high24H, low24H: Double?
    let priceChange24H: Double?
    let priceChangePercentage24H: Double?
    let marketCapChange24H: Double?
    let marketCapChangePercentage24H: Double?
    let circulatingSupply, totalSupply, maxSupply, ath: Double?
    let athChangePercentage: Double?
    let athDate: String?
    let atl, atlChangePercentage: Double?
    let atlDate: String?
    let lastUpdated: String?
    let sparklineIn7D: SparklineIn7D?
    let priceChangePercentage24HInCurrency: Double?
    let currentHoldings: Double?
    
    enum CodingKeys: String, CodingKey {
        case id, symbol, name, image
        case currentPrice = "current_price"
        case marketCap = "market_cap"
        case marketCapRank = "market_cap_rank"
        case fullyDilutedValuation = "fully_diluted_valuation"
        case totalVolume = "total_volume"
        case high24H = "high_24h"
        case low24H = "low_24h"
        case priceChange24H = "price_change_24h"
        case priceChangePercentage24H = "price_change_percentage_24h"
        case marketCapChange24H = "market_cap_change_24h"
        case marketCapChangePercentage24H = "market_cap_change_percentage_24h"
        case circulatingSupply = "circulating_supply"
        case totalSupply = "total_supply"
        case maxSupply = "max_supply"
        case ath
        case athChangePercentage = "ath_change_percentage"
        case athDate = "ath_date"
        case atl
        case atlChangePercentage = "atl_change_percentage"
        case atlDate = "atl_date"
        case lastUpdated = "last_updated"
        case sparklineIn7D = "sparkline_in_7d"
        case priceChangePercentage24HInCurrency = "price_change_percentage_24h_in_currency"
        case currentHoldings
    }
    
    var rank: Int {
        return Int(marketCapRank ?? 0)
    }
    
    struct SparklineIn7D: Codable, Hashable {
        let price: [Double]?
    }
    //CoinModel is depreciated
    static let sample = CoinModel(
        id: "bitcoin",
        symbol: "btc",
        name: "Bitcoin",
        image: "https://assets.coingecko.com/coins/images/1/large/bitcoin.png",
        currentPrice: 6140800.0,
        marketCap: 114173109901000.0,
        marketCapRank: 1,
        fullyDilutedValuation: 128538561130300.0,
        totalVolume: 6719095298000.0,
        high24H: 6200000.0,
        low24H: 5900000.0,
        priceChange24H: 395200.0,
        priceChangePercentage24H: 6.88,
        marketCapChange24H: 7211068187900.0,
        marketCapChangePercentage24H: 6.74,
        circulatingSupply: 18653043,
        totalSupply: 21000000,
        maxSupply: 21000000,
        ath: 6300000.0,
        athChangePercentage: -2.5,
        athDate: "2021-03-13T20:49:26.606Z",
        atl: 5500.0,
        atlChangePercentage: 90020.24,
        atlDate: "2013-07-06T00:00:00.000Z",
        lastUpdated: "2026-11-06T23:00:00.000Z",
        sparklineIn7D: CoinModel.SparklineIn7D(price: [5800000, 5850000, 5900000, 6050000, 6140800]),
        priceChangePercentage24HInCurrency: 395200.0,
        currentHoldings: 1.5
    )
}
