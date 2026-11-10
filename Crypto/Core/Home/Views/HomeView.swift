//
//  HomeView.swift
//  Crypto
//
//  Created by Sahil Prasad on 05/11/26.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var viewModel: HomeViewModel
    @StateObject private var newsService = CryptoNewsDataService()
    @Namespace private var filterAnimation
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.background
                    .ignoresSafeArea()
                
                VStack(spacing: 12) {
                    // 1. Full-Bleed News Banner with Overlaid Headline (Ignores Top Safe Area)
                    CryptoNewsBannerView(newsService: newsService)
                    
                    // 2. Coin Search Bar Below News Banner
                    coinSearchBar
                        .padding(.horizontal, 12)
                    
                    // 3. Interactive Filter Chips (Pills)
                    filterChipsBar
                    
                    // 4. Column Titles / Sort Controls
                    columnTitles
                    
                    // 5. Coin List / Content
                    coinContentList
                }
                .ignoresSafeArea(edges: .top)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: CoinModel.self) { coin in
                CoinDetailView(coin: coin)
            }
        }
    }
}

// MARK: - Subviews & Extensions
extension HomeView {
    
    // MARK: - Coin Search Bar (Below News Banner)
    private var coinSearchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.subheadline)
                .foregroundStyle(
                    viewModel.searchText.isEmpty ? Color.secondaryText : Color.accent
                )
            
            TextField("Search coins by name or symbol...", text: $viewModel.searchText)
                .font(.subheadline)
                .foregroundStyle(Color.accent)
                .autocorrectionDisabled(true)
                .textInputAutocapitalization(.never)
            
            if !viewModel.searchText.isEmpty {
                Button {
                    HapticManager.impact(style: .light)
                    withAnimation(.easeInOut(duration: 0.2)) {
                        viewModel.searchText = ""
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(Color.secondaryText)
                }
                .buttonStyle(.plain)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.secondary.opacity(0.12))
        )
    }
    
    // MARK: - Filter Chips (Pills)
    private var filterChipsBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(FilterOption.allCases, id: \.self) { filter in
                    let isSelected = viewModel.filterOption == filter
                    
                    Button {
                        HapticManager.selection()
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                            viewModel.filterOption = filter
                        }
                    } label: {
                        HStack(spacing: 5) {
                            if filter == .gainers {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.caption2)
                            } else if filter == .losers {
                                Image(systemName: "chart.line.downtrend.xyaxis")
                                    .font(.caption2)
                            } else if filter == .favorites {
                                Image(systemName: "star.fill")
                                    .font(.caption2)
                            }
                            
                            Text(filter.rawValue)
                                .font(.caption)
                                .fontWeight(.semibold)
                            
                            if filter == .favorites && !viewModel.favoriteCoinIDs.isEmpty {
                                Text("\(viewModel.favoriteCoinIDs.count)")
                                    .font(.caption2)
                                    .bold()
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 1)
                                    .background(Color.yellow.opacity(0.3))
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .foregroundStyle(isSelected ? Color.background : Color.accent)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(Color.accent)
                                    .matchedGeometryEffect(id: "active_pill", in: filterAnimation)
                            } else {
                                Capsule()
                                    .fill(Color.secondary.opacity(0.12))
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 2)
        }
    }
    
    // MARK: - Interactive Column Titles (Sort Controls)
    private var columnTitles: some View {
        HStack(spacing: 8) {
            // Rank / Coin Sort
            HStack(spacing: 4) {
                Text("Coin")
                Image(systemName: "arrow.up.and.down")
                    .font(.system(size: 9))
                    .foregroundStyle(
                        (viewModel.sortOption == .rank || viewModel.sortOption == .rankReversed) ? Color.accent : Color.secondary.opacity(0.4)
                    )
                    .rotationEffect(Angle(degrees: viewModel.sortOption == .rankReversed ? 180 : 0))
            }
            .onTapGesture {
                HapticManager.impact(style: .light)
                withAnimation(.spring(response: 0.3)) {
                    viewModel.sortOption = (viewModel.sortOption == .rank) ? .rankReversed : .rank
                }
            }
            
            Spacer()
            
            // 7-Day Trend Header
            Text("7D Trend")
                .frame(width: 60)
            
            Spacer()
            
            // 24h Change Sort
            HStack(spacing: 4) {
                Text("24h %")
                Image(systemName: "arrow.up.and.down")
                    .font(.system(size: 9))
                    .foregroundStyle(
                        (viewModel.sortOption == .change || viewModel.sortOption == .changeReversed) ? Color.accent : Color.secondary.opacity(0.4)
                    )
                    .rotationEffect(Angle(degrees: viewModel.sortOption == .changeReversed ? 180 : 0))
            }
            .onTapGesture {
                HapticManager.impact(style: .light)
                withAnimation(.spring(response: 0.3)) {
                    viewModel.sortOption = (viewModel.sortOption == .change) ? .changeReversed : .change
                }
            }
            
            // Price Sort
            HStack(spacing: 4) {
                Text("Price")
                Image(systemName: "arrow.up.and.down")
                    .font(.system(size: 9))
                    .foregroundStyle(
                        (viewModel.sortOption == .price || viewModel.sortOption == .priceReversed) ? Color.accent : Color.secondary.opacity(0.4)
                    )
                    .rotationEffect(Angle(degrees: viewModel.sortOption == .priceReversed ? 180 : 0))
            }
            .frame(width: 70, alignment: .trailing)
            .onTapGesture {
                HapticManager.impact(style: .light)
                withAnimation(.spring(response: 0.3)) {
                    viewModel.sortOption = (viewModel.sortOption == .price) ? .priceReversed : .price
                }
            }
        }
        .font(.caption2)
        .fontWeight(.semibold)
        .foregroundStyle(Color.secondaryText)
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }
    
    // MARK: - Coin Content List
    private var coinContentList: some View {
        Group {
            if viewModel.isLoading && viewModel.allCoins.isEmpty {
                VStack(spacing: 14) {
                    Spacer()
                    ProgressView()
                        .scaleEffect(1.1)
                    Text("Loading live market prices...")
                        .font(.caption)
                        .foregroundStyle(Color.secondaryText)
                    Spacer()
                }
            } else if let errorMessage = viewModel.errorMessage, viewModel.allCoins.isEmpty {
                VStack(spacing: 14) {
                    Spacer()
                    Image(systemName: "wifi.exclamationmark")
                        .font(.system(size: 42))
                        .foregroundStyle(Color.orange)
                    
                    Text("Connection Issue")
                        .font(.headline)
                        .foregroundStyle(Color.accent)
                    
                    Text(errorMessage)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.secondaryText)
                        .padding(.horizontal, 32)
                    
                    Button {
                        viewModel.reloadData()
                    } label: {
                        Text("Retry")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 8)
                            .background(Color.accent)
                            .foregroundStyle(Color.background)
                            .clipShape(Capsule())
                    }
                    .padding(.top, 4)
                    Spacer()
                }
                .padding()
            } else if viewModel.filteredCoins.isEmpty {
                emptyStateView
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.filteredCoins) { coin in
                            NavigationLink(value: coin) {
                                CoinRowView(coin: coin)
                            }
                            .buttonStyle(.plain)
                            .transition(.opacity.combined(with: .scale(scale: 0.98)))
                        }
                        
                        Text("Market data powered by CoinGecko")
                            .font(.caption2)
                            .foregroundStyle(Color.secondaryText.opacity(0.75))
                            .padding(.top, 8)
                            .padding(.bottom, 4)
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 20)
                }
                .refreshable {
                    viewModel.reloadData()
                    newsService.fetchNews(force: true)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            if viewModel.filterOption == .favorites {
                Image(systemName: "star.slash")
                    .font(.system(size: 48))
                    .foregroundStyle(Color.yellow.opacity(0.8))
                
                Text("Your Watchlist is Empty")
                    .font(.headline)
                    .foregroundStyle(Color.accent)
                
                Text("Tap the star icon next to any coin to monitor your favorites here.")
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.secondaryText)
                    .padding(.horizontal, 32)
                
                Button {
                    withAnimation {
                        viewModel.filterOption = .all
                    }
                } label: {
                    Text("Explore All Coins")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.accent)
                        .foregroundStyle(Color.background)
                        .clipShape(Capsule())
                }
                .padding(.top, 4)
            } else {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 44))
                    .foregroundStyle(Color.secondary.opacity(0.6))
                
                Text("No Coins Found")
                    .font(.headline)
                    .foregroundStyle(Color.accent)
                
                if !viewModel.searchText.isEmpty {
                    Text("No matches for \"\(viewModel.searchText)\". Try searching for another symbol or name.")
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.secondaryText)
                        .padding(.horizontal, 32)
                }
            }
            
            Spacer()
        }
        .padding()
    }
}

#Preview {
    HomeView()
        .environmentObject(HomeViewModel())
}
