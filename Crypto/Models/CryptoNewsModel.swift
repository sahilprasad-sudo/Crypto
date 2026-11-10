//
//  CryptoNewsModel.swift
//  Crypto
//
//  Created by Sahil Prasad on 06/11/26.
//

import Foundation

struct NewsDataResponse: Codable {
    let status: String?
    let totalResults: Int?
    let results: [CryptoNewsArticle]?
}

struct CryptoNewsArticle: Identifiable, Codable, Hashable {
    let id: String
    let articleId: String?
    let title: String?
    let link: String?
    let description: String?
    let pubDate: String?
    let imageUrl: String?
    let sourceId: String?
    let sourceName: String?
    let sourceIcon: String?
    let coin: [String]?
    
    var displayTitle: String {
        guard let title = title, !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "Crypto News Update"
        }
        return title
    }
    
    enum CodingKeys: String, CodingKey {
        case articleId = "article_id"
        case title
        case link
        case description
        case pubDate
        case imageUrl = "image_url"
        case sourceId = "source_id"
        case sourceName = "source_name"
        case sourceIcon = "source_icon"
        case coin
    }
    
    init(
        articleId: String?,
        title: String?,
        link: String?,
        description: String?,
        pubDate: String?,
        imageUrl: String?,
        sourceId: String?,
        sourceName: String?,
        sourceIcon: String?,
        coin: [String]?
    ) {
        self.articleId = articleId
        self.id = articleId ?? UUID().uuidString
        self.title = title
        self.link = link
        self.description = description
        self.pubDate = pubDate
        self.imageUrl = imageUrl
        self.sourceId = sourceId
        self.sourceName = sourceName
        self.sourceIcon = sourceIcon
        self.coin = coin
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let artId = try container.decodeIfPresent(String.self, forKey: .articleId)
        self.articleId = artId
        self.id = (artId != nil && !artId!.isEmpty) ? artId! : UUID().uuidString
        self.title = try container.decodeIfPresent(String.self, forKey: .title)
        self.link = try container.decodeIfPresent(String.self, forKey: .link)
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
        self.pubDate = try container.decodeIfPresent(String.self, forKey: .pubDate)
        self.imageUrl = try container.decodeIfPresent(String.self, forKey: .imageUrl)
        self.sourceId = try container.decodeIfPresent(String.self, forKey: .sourceId)
        self.sourceName = try container.decodeIfPresent(String.self, forKey: .sourceName)
        self.sourceIcon = try container.decodeIfPresent(String.self, forKey: .sourceIcon)
        self.coin = try container.decodeIfPresent([String].self, forKey: .coin)
    }
    
    static let sampleNews: [CryptoNewsArticle] = [
        CryptoNewsArticle(
            articleId: "sample-1",
            title: "Bitcoin surges to new heights as institutional adoption accelerates globally",
            link: "https://newsdata.io",
            description: "Crypto markets experience renewed momentum following significant ETF inflows and positive regulatory signals worldwide.",
            pubDate: "Just now",
            imageUrl: "https://images.unsplash.com/photo-1518770660439-4636190af475?w=600&auto=format&fit=crop&q=80",
            sourceId: "coindesk",
            sourceName: "CoinDesk",
            sourceIcon: nil,
            coin: ["BTC"]
        ),
        CryptoNewsArticle(
            articleId: "sample-2",
            title: "Ethereum layer-2 activity reaches all-time high with record transaction volume",
            link: "https://newsdata.io",
            description: "Total value locked across Ethereum layer-2 networks climbs as transaction fees decrease.",
            pubDate: "10m ago",
            imageUrl: "https://images.unsplash.com/photo-1622979135225-d2ba269bc1df?w=600&auto=format&fit=crop&q=80",
            sourceId: "cointelegraph",
            sourceName: "CoinTelegraph",
            sourceIcon: nil,
            coin: ["ETH"]
        ),
        CryptoNewsArticle(
            articleId: "sample-3",
            title: "Indian Crypto market capitalization surpasses ₹250 Trillion milestone",
            link: "https://newsdata.io",
            description: "Domestic retail trading surges as major tokens rally across local INR pairs.",
            pubDate: "25m ago",
            imageUrl: "https://images.unsplash.com/photo-1621416894569-0f39ed31d247?w=600&auto=format&fit=crop&q=80",
            sourceId: "crypto-briefing",
            sourceName: "CryptoBriefing",
            sourceIcon: nil,
            coin: ["BTC", "SOL", "INR"]
        )
    ]
}
