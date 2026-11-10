//
//  CryptoArticleDetailView.swift
//  Crypto
//
//  Created by Sahil Prasad on 06/11/26.
//

import SwiftUI

struct CryptoArticleDetailView: View {
    let article: CryptoNewsArticle
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if let imageUrlString = article.imageUrl,
                       let encodedString = imageUrlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                       let url = URL(string: encodedString) {
                        AsyncImage(url: url) { phase in
                            if let image = phase.image {
                                image
                                    .resizable()
                                    .scaledToFit()
                                    .cornerRadius(12)
                            }
                        }
                    }
                    
                    Text(article.displayTitle)
                        .font(.title3)
                        .bold()
                        .foregroundStyle(Color.accent)
                    
                    HStack {
                        Text(article.sourceName ?? "Crypto News")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.secondaryText)
                        
                        if let date = article.pubDate {
                            Text("• \(date)")
                                .font(.caption2)
                                .foregroundStyle(Color.secondaryText)
                        }
                    }
                    
                    if let desc = article.description {
                        Text(desc)
                            .font(.body)
                            .foregroundStyle(Color.accent)
                            .padding(.top, 6)
                    }
                    
                    if let linkString = article.link,
                       let encodedLink = linkString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                       let url = URL(string: encodedLink) {
                        Link(destination: url) {
                            HStack {
                                Text("Open Full Story in Browser")
                                Image(systemName: "arrow.up.right")
                            }
                            .font(.subheadline)
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accent)
                            .foregroundStyle(Color.background)
                            .cornerRadius(12)
                        }
                        .padding(.top, 16)
                    }
                }
                .padding()
            }
            .background(Color.background.ignoresSafeArea())
            .navigationTitle("News Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
