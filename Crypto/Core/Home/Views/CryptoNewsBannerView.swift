//
//  CryptoNewsBannerView.swift
//  Crypto
//
//  Created by Sahil Prasad on 06/11/26.
//

import SwiftUI
import Combine

struct CryptoNewsBannerView: View {
    @ObservedObject var newsService: CryptoNewsDataService
    @State private var currentIndex: Int = 0
    @State private var showAllNewsSheet = false
    @State private var selectedArticle: CryptoNewsArticle? = nil
    
    // Auto-scroll news ticker every 5 seconds
    private let timer = Timer.publish(every: 5.0, on: .main, in: .common).autoconnect()
    
    private let bannerHeight: CGFloat = 230
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if !newsService.articles.isEmpty {
                let currentArticle = newsService.articles[currentIndex % newsService.articles.count]
                
                // 1. Full-bleed background image covering the entire banner area
                GeometryReader { geo in
                    articleBackgroundImage(for: currentArticle, size: geo.size)
                }
                
                // 2. Dark gradient scrim so headline text is always legible on top of the image
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.35),
                        Color.black.opacity(0.2),
                        Color.black.opacity(0.85)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                
                // 3. Overlaid Content (Top bar + Headline on top of image)
                VStack(alignment: .leading, spacing: 8) {
                    Spacer()
                    
                    HStack(alignment: .center, spacing: 8) {
                        Text("NEWS")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.yellow)
                            .foregroundStyle(Color.black)
                            .clipShape(Capsule())
                        
                        Text(currentArticle.sourceName ?? "Crypto News")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.white.opacity(0.9))
                            .lineLimit(1)
                        
                        if let pubDate = currentArticle.pubDate, !pubDate.isEmpty {
                            Text("•")
                                .font(.caption)
                                .foregroundStyle(Color.white.opacity(0.75))
                            Text(String(pubDate.prefix(10)))
                                .font(.caption)
                                .foregroundStyle(Color.white.opacity(0.8))
                                .lineLimit(1)
                        }
                        
                        Spacer()
                        
                        // Button to open full news list
                        Button {
                            HapticManager.impact(style: .light)
                            showAllNewsSheet = true
                        } label: {
                            Image(systemName: "newspaper.fill")
                                .font(.subheadline)
                                .foregroundStyle(Color.white)
                                .frame(width: 34, height: 34)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                    
                    // Headline overlaid on top of the image
                    Button {
                        selectedArticle = currentArticle
                    } label: {
                        Text(currentArticle.displayTitle)
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundStyle(Color.white)
                            .lineLimit(3)
                            .multilineTextAlignment(.leading)
                            .shadow(color: Color.black.opacity(0.5), radius: 4, x: 0, y: 2)
                            .id("headline_\(currentIndex)")
                            .transition(.push(from: .bottom).combined(with: .opacity))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 14)
            } else {
                fallbackBackground
                
                LinearGradient(
                    colors: [Color.black.opacity(0.2), Color.black.opacity(0.75)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("CRYPTO NEWS")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.white.opacity(0.8))
                    
                    Text("Loading latest crypto headlines...")
                        .font(.headline)
                        .foregroundStyle(Color.white)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: bannerHeight)
        .clipped()
        .contentShape(Rectangle())
        .onTapGesture {
            guard !newsService.articles.isEmpty else { return }
            selectedArticle = newsService.articles[currentIndex % newsService.articles.count]
        }
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    guard !newsService.articles.isEmpty else { return }
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        if value.translation.width < 0 {
                            currentIndex = (currentIndex + 1) % newsService.articles.count
                        } else if value.translation.width > 0 {
                            currentIndex = (currentIndex - 1 + newsService.articles.count) % newsService.articles.count
                        }
                    }
                }
        )
        .onReceive(timer) { _ in
            guard !newsService.articles.isEmpty else { return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                currentIndex = (currentIndex + 1) % newsService.articles.count
            }
        }
        .sheet(isPresented: $showAllNewsSheet) {
            CryptoNewsSheetView(newsService: newsService)
        }
        .sheet(item: $selectedArticle) { article in
            CryptoArticleDetailView(article: article)
        }
    }
    
    @ViewBuilder
    private func articleBackgroundImage(for article: CryptoNewsArticle, size: CGSize) -> some View {
        if let imageUrlString = article.imageUrl,
           let encoded = imageUrlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
           let url = URL(string: encoded) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    fallbackBackground
                        .overlay(ProgressView().tint(.white))
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: size.width, height: size.height)
                        .clipped()
                case .failure:
                    fallbackBackground
                @unknown default:
                    fallbackBackground
                }
            }
            .frame(width: size.width, height: size.height)
            .id("bg_img_\(article.id)")
            .transition(.opacity)
        } else {
            fallbackBackground
                .frame(width: size.width, height: size.height)
        }
    }
    
    private var fallbackBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.12, blue: 0.24),
                    Color(red: 0.16, green: 0.22, blue: 0.38)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            Image(systemName: "bitcoinsign.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(Color.white.opacity(0.12))
        }
    }
}

#Preview {
    CryptoNewsBannerView(newsService: CryptoNewsDataService())
        .ignoresSafeArea(edges: .top)
}
