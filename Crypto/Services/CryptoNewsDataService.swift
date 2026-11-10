//
//  CryptoNewsDataService.swift
//  Crypto
//
//  Created by Sahil Prasad on 06/11/26.
//

import Foundation
import Combine
import UIKit

class CryptoNewsDataService: ObservableObject {
    
    
    static var apiKey: String {
        APIConfig.newsDataAPIKey
    }
    
    
    static let refreshInterval: TimeInterval = 20 * 60
   
    
    @Published var articles: [CryptoNewsArticle] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var lastUpdated: Date? = nil
    
    private var cancellables = Set<AnyCancellable>()
    private var refreshTimer: AnyCancellable?
    
    private let cachedArticlesKey = "cached_crypto_news_articles"
    private let lastFetchTimeKey = "last_crypto_news_fetch_timestamp"
    
    private var isPreview: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" ||
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PLAYGROUNDS"] == "1"
    }
    
    init() {
        if isPreview {
            self.articles = CryptoNewsArticle.sampleNews
        } else {
            loadCachedNews()
            fetchNewsIfNeeded()
            startPeriodicRefresh()
            observeAppForeground()
        }
    }
    
    // Automatically triggers every 20 minutes while app is active
    private func startPeriodicRefresh() {
        refreshTimer?.cancel()
        refreshTimer = Timer.publish(every: Self.refreshInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.fetchNews(force: true)
            }
    }
    
    // Also checks if 20 minutes have elapsed when returning to the app from background
    private func observeAppForeground() {
        NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.fetchNewsIfNeeded()
            }
            .store(in: &cancellables)
    }
    
    /// Fetches from NewsData.io only if 20 minutes have passed since the last successful fetch (or if no cached articles exist).
    func fetchNewsIfNeeded() {
        if let lastFetch = lastUpdated {
            let elapsed = Date().timeIntervalSince(lastFetch)
            if elapsed < Self.refreshInterval && !articles.isEmpty {
                return
            }
        }
        fetchNews(force: true)
    }
    
    func fetchNews(force: Bool = false) {
        // If running inside Xcode Canvas Previews, use sample data immediately
        if isPreview {
            self.articles = CryptoNewsArticle.sampleNews
            return
        }
        
        // Respect the 20-minute cooldown unless forced or cache is empty
        if !force, let lastFetch = lastUpdated {
            let elapsed = Date().timeIntervalSince(lastFetch)
            if elapsed < Self.refreshInterval && !articles.isEmpty {
                return
            }
        }
        
        // If API key is empty or default placeholder, use sample news
        guard Self.apiKey != "YOUR_API_KEY_HERE" && !Self.apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            self.articles = CryptoNewsArticle.sampleNews
            return
        }
        
        let endpoint = "https://newsdata.io/api/1/crypto?apikey=\(Self.apiKey)&language=en&removeduplicate=1"
        guard let url = URL(string: endpoint) else {
            self.errorMessage = "Invalid newsdata.io URL"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        NetworkingManager.download(url: url)
            .decode(type: NewsDataResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                    if self?.articles.isEmpty == true {
                        self?.articles = CryptoNewsArticle.sampleNews
                    }
                }
            }, receiveValue: { [weak self] (response) in
                guard let self = self else { return }
                if let rawArticles = response.results, !rawArticles.isEmpty {
                    var uniqueList: [CryptoNewsArticle] = []
                    var seenIds = Set<String>()
                    for article in rawArticles {
                        if !seenIds.contains(article.id) {
                            seenIds.insert(article.id)
                            uniqueList.append(article)
                        }
                    }
                    self.articles = uniqueList
                    let now = Date()
                    self.lastUpdated = now
                    self.saveCache(articles: uniqueList, timestamp: now)
                } else if self.articles.isEmpty {
                    self.articles = CryptoNewsArticle.sampleNews
                }
                self.isLoading = false
            })
            .store(in: &cancellables)
    }
    
    // MARK: - Persistent 20-Minute Cache
    
    private func saveCache(articles: [CryptoNewsArticle], timestamp: Date) {
        if let encoded = try? JSONEncoder().encode(articles) {
            UserDefaults.standard.set(encoded, forKey: cachedArticlesKey)
            UserDefaults.standard.set(timestamp.timeIntervalSince1970, forKey: lastFetchTimeKey)
        }
    }
    
    private func loadCachedNews() {
        let timestamp = UserDefaults.standard.double(forKey: lastFetchTimeKey)
        if timestamp > 0 {
            self.lastUpdated = Date(timeIntervalSince1970: timestamp)
        }
        if let data = UserDefaults.standard.data(forKey: cachedArticlesKey),
           let decoded = try? JSONDecoder().decode([CryptoNewsArticle].self, from: data),
           !decoded.isEmpty {
            self.articles = decoded
        }
    }
    
    deinit {
        refreshTimer?.cancel()
    }
}
