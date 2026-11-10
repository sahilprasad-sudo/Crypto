//
//  CryptoNewsSheetView.swift
//  Crypto
//
//  Created by Sahil Prasad on 06/11/26.
//

import SwiftUI

struct CryptoNewsSheetView: View {
    @ObservedObject var newsService: CryptoNewsDataService
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.background
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        ForEach(newsService.articles) { article in
                            CryptoArticleCard(article: article)
                        }
                    }
                    .padding()
                }
                .refreshable {
                    newsService.fetchNews(force: true)
                }
            }
            .navigationTitle("Crypto News")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(Color.accent)
                }
            }
        }
    }
}
