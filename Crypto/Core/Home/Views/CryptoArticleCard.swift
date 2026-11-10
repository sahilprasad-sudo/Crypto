//
//  CryptoArticleCard.swift
//  Crypto
//
//  Created by Sahil Prasad on 06/11/26.
//

import SwiftUI

struct CryptoArticleCard: View {
    let article: CryptoNewsArticle
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Source & Date
            HStack {
                Text(article.sourceName ?? "Crypto News")
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundStyle(Color.accent)
                
                Spacer()
                
                if let pubDate = article.pubDate, !pubDate.isEmpty {
                    Text(String(pubDate.prefix(16)))
                        .font(.caption2)
                        .foregroundStyle(Color.secondaryText)
                }
            }
            
            // Thumbnail Image if present
            if let imageUrlString = article.imageUrl,
               let encodedString = imageUrlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
               let url = URL(string: encodedString) {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(height: 140)
                            .clipped()
                            .cornerRadius(8)
                    }
                }
            }
            
            // Title
            Text(article.displayTitle)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundStyle(Color.accent)
                .lineLimit(3)
            
            // Description
            if let desc = article.description, !desc.isEmpty {
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(Color.secondaryText)
                    .lineLimit(2)
            }
            
            // Link Button
            if let linkString = article.link,
               let encodedLink = linkString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
               let url = URL(string: encodedLink) {
                Link(destination: url) {
                    HStack(spacing: 4) {
                        Text("Read on \(article.sourceName ?? "Publisher")")
                        Image(systemName: "arrow.up.right")
                    }
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.accent)
                    .padding(.top, 4)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.background)
                .shadow(color: Color.accent.opacity(0.06), radius: 6, x: 0, y: 2)
        )
    }
}
