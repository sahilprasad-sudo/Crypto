//
//  HomeViewModel.swift
//  Crypto
//
//  Created by Sahil Prasad on 05/11/26.
//

import Foundation
import Combine
import SwiftUI

enum SortOption: String, CaseIterable {
    case rank
    case rankReversed
    case price
    case priceReversed
    case change
    case changeReversed
}

enum FilterOption: String, CaseIterable {
    case all = "All"
    case gainers = "Top Gainers"
    case losers = "Top Losers"
    case favorites = "Watchlist"
}

class HomeViewModel: ObservableObject {
    @Published var allCoins: [CoinModel] = []
    @Published var filteredCoins: [CoinModel] = []
    @Published var searchText: String = ""
    @Published var sortOption: SortOption = .rank
    @Published var filterOption: FilterOption = .all
    @Published var favoriteCoinIDs: Set<String> = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private let dataService = CoinDataService()
    private var cancellables = Set<AnyCancellable>()
    private let favoritesKey = "user_favorite_coin_ids"
    
    init() {
        loadFavorites()
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
            self.allCoins = [CoinModel.sample]
            self.filteredCoins = [CoinModel.sample]
        } else {
            addSubscribers()
        }
    }
    
    func addSubscribers() {
        dataService.$allCoins
            .receive(on: DispatchQueue.main)
            .sink { [weak self] returnedCoins in
                self?.allCoins = returnedCoins
            }
            .store(in: &cancellables)
            
        dataService.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] loading in
                self?.isLoading = loading
            }
            .store(in: &cancellables)
            
        dataService.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                self?.errorMessage = message
            }
            .store(in: &cancellables)
        
        Publishers.CombineLatest4($allCoins, $searchText, $sortOption, $filterOption)
            .combineLatest($favoriteCoinIDs)
            .map { [weak self] (tuple, favorites) -> [CoinModel] in
                let (coins, search, sort, filter) = tuple
                return self?.filterAndSortCoins(
                    coins: coins,
                    search: search,
                    sort: sort,
                    filter: filter,
                    favorites: favorites
                ) ?? []
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] returnedCoins in
                self?.filteredCoins = returnedCoins
            }
            .store(in: &cancellables)
    }
    
    private func filterAndSortCoins(
        coins: [CoinModel],
        search: String,
        sort: SortOption,
        filter: FilterOption,
        favorites: Set<String>
    ) -> [CoinModel] {
        var result = coins
        switch filter {
        case .all:
            break
        case .gainers:
            result = result.filter { ($0.priceChangePercentage24H ?? 0) > 0 }
        case .losers:
            result = result.filter { ($0.priceChangePercentage24H ?? 0) < 0 }
        case .favorites:
            result = result.filter { favorites.contains($0.id) }
        }
        
        if !search.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let lowercasedSearch = search.lowercased()
            result = result.filter { coin in
                coin.name.lowercased().contains(lowercasedSearch) ||
                coin.symbol.lowercased().contains(lowercasedSearch) ||
                coin.id.lowercased().contains(lowercasedSearch)
            }
        }
        
        switch sort {
        case .rank:
            result.sort { $0.rank < $1.rank }
        case .rankReversed:
            result.sort { $0.rank > $1.rank }
        case .price:
            result.sort {
                let p0 = $0.currentPrice
                let p1 = $1.currentPrice
                return (p0.isNaN ? 0 : p0) > (p1.isNaN ? 0 : p1)
            }
        case .priceReversed:
            result.sort {
                let p0 = $0.currentPrice
                let p1 = $1.currentPrice
                return (p0.isNaN ? 0 : p0) < (p1.isNaN ? 0 : p1)
            }
        case .change:
            result.sort {
                let c0 = $0.priceChangePercentage24H ?? 0
                let c1 = $1.priceChangePercentage24H ?? 0
                return (c0.isNaN ? 0 : c0) > (c1.isNaN ? 0 : c1)
            }
        case .changeReversed:
            result.sort {
                let c0 = $0.priceChangePercentage24H ?? 0
                let c1 = $1.priceChangePercentage24H ?? 0
                return (c0.isNaN ? 0 : c0) < (c1.isNaN ? 0 : c1)
            }
        }
        
        return result
    }
    
    // MARK: - Actions
    
    func reloadData() {
        HapticManager.impact(style: .light)
        dataService.getCoins()
    }
    
    func toggleFavorite(coin: CoinModel) {
        if favoriteCoinIDs.contains(coin.id) {
            favoriteCoinIDs.remove(coin.id)
        } else {
            favoriteCoinIDs.insert(coin.id)
        }
        saveFavorites()
        HapticManager.impact(style: .medium)
    }
    
    func isFavorite(coin: CoinModel) -> Bool {
        favoriteCoinIDs.contains(coin.id)
    }
    
    private func saveFavorites() {
        let array = Array(favoriteCoinIDs)
        UserDefaults.standard.set(array, forKey: favoritesKey)
    }
    
    private func loadFavorites() {
        if let array = UserDefaults.standard.stringArray(forKey: favoritesKey) {
            favoriteCoinIDs = Set(array)
        }
    }
}
