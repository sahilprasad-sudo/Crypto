//
//  CoinDataService.swift
//  Crypto
//
//  Created by Sahil Prasad on 05/11/26.
//

import Foundation
import Combine

class CoinDataService {
    @Published var allCoins: [CoinModel] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    var coinSubscription: AnyCancellable?
    
    private let cachedCoinsKey = "cached_market_coins_v1"
    
    init() {
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
            self.allCoins = [CoinModel.sample]
        } else {
            loadCachedCoins()
            getCoins()
        }
    }
    
    func getCoins() {
        guard let url = URL(string: "https://api.coingecko.com/api/v3/coins/markets?vs_currency=inr&order=market_cap_desc&per_page=250&page=1&sparkline=true&price_change_percentage=24h") else {
            return
        }
        
        isLoading = true
        errorMessage = nil
        coinSubscription?.cancel()
        
        coinSubscription = NetworkingManager.download(url: url)
            .decode(type: [CoinModel].self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    if self.allCoins.isEmpty {
                        self.errorMessage = "Unable to load live market prices. Please check your connection and try again."
                    }
                    NetworkingManager.handleCompletion(completion: .failure(error))
                }
            }, receiveValue: { [weak self] (returnedCoins) in
                guard let self = self else { return }
                self.allCoins = returnedCoins
                self.isLoading = false
                self.errorMessage = nil
                self.saveCachedCoins(returnedCoins)
                self.coinSubscription?.cancel()
            })
    }
    
    private func saveCachedCoins(_ coins: [CoinModel]) {
        if let encoded = try? JSONEncoder().encode(coins) {
            UserDefaults.standard.set(encoded, forKey: cachedCoinsKey)
        }
    }
    
    private func loadCachedCoins() {
        if let data = UserDefaults.standard.data(forKey: cachedCoinsKey),
           let decoded = try? JSONDecoder().decode([CoinModel].self, from: data),
           !decoded.isEmpty {
            self.allCoins = decoded
        }
    }
}
