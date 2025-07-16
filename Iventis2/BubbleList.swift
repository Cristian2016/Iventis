//
//  BubbleList.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 25.10.2024.

import SwiftUI
import SwiftData
import MyPackage
import AppIntents //1 SiriTipView visible if AppShortcutsProvider implemented

struct BubbleList: View {
    @AppStorage(.Key.appPurchase) private var appPurchase = false
    
    @AppStorage(HideOrdinary.key) private var hide = HideOrdinary()
    
    @Environment(ViewModel.self) private var viewModel
    
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.colorScheme) private var colorScheme
    
    @Query(animation: .default) private var bubbles:[Bubble]
    
    private var filteredBubbles:[Bubble] {
        if hide.ordinary {
            return bubbles.filter { $0.favoriteDate != nil }
        } else {
            return bubbles
        }
    }
    
    //MARK: -
    var body: some View {
        List {
            if bubbles.isEmpty { EmptyList(show: bubbles.isEmpty) }

            Section {//favorite bubbles
                ForEach(filteredBubbles) { bubble in
                    let isFavorite = bubble.favoriteDate != nil
                    let background = isFavorite ? Color.background : .clear
                    
                    ZStack {
                        NavigationLink { } label: { }
                        BubbleCell(bubble: bubble)
                    }
                    .listRowBackground(background)
                }
                .listRowInsets(cellInsets)
            }
            
            if hide.ordinary { SmallBubbleList }
        }
        .navigationDestination(for: Bubble.self) {
            DetailView(bubble: $0)
                .toolbar { ToolbarItem { SleepDisplayButton() }}
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(gradient)
        .overlay(alignment: .leading) { LeftStrip() }
        .toolbar {
            ToolbarItem { favButton }
            ToolbarItem { SleepDisplayButton() }
            ToolbarItem { PlusButton() }
        }
        .onChange(of: bubbles.count) {
            showAppStoreLabel($1)
        }
        .onAppear {
            showAppStoreLabel(bubbles.count)
        }
        .blur(radius: bluriness)
    }
    
    //MARK: -
    private var showHint:Bool {
        verticalSizeClass == .regular && viewModel.secretary.overlays.isEmpty && bubbles.count < 4
    }

    private var bluriness:CGFloat {
        viewModel.secretary.overlays.isEmpty ? 0.0 : 4.0
    }

    private func showAppStoreLabel(_ count:Int) {
        let showAppStoreLabel = !appPurchase && count >= 2
        viewModel.secretary.showAppStoreLabel = showAppStoreLabel
    }
    
    let cellInsets = EdgeInsets(top: 16, leading: 6, bottom: 16, trailing: 6)
    
    private var gradient: Gradient {
        colorScheme == .light ? lightGradient : darkGradient
    }
    
    private let lightGradient = Gradient(colors: [
        .background, .list.mix(with: .white, by: 0.4),
        .mint.mix(with: .white, by: 0.4)
    ])
    
    private let darkGradient = Gradient(colors: [
        .background, .list
    ])
    
    let array:[LocalizedStringKey] = ["Tap here!", "Shake device!"]
    
    //MARK: - Lego
    @ViewBuilder
    private var favButton:some View {
        let favorites = bubbles.compactMap(\.favoriteDate) //⚠️ fix
        
        let image = hide.ordinary ? "star.fill" : "star"
        
        if !favorites.isEmpty {
            Button {
                hide.toggle()
            } label: {
                Label("Favorites", systemImage: image)
            }
        }
    }
    
    private var SmallBubbleList:some View {
        Section {
            ScrollView(.horizontal) {
                HStack {
                    let filtered = bubbles.filter {
                        $0.favoriteDate == nil && !$0.markedForDeletion
                    }
                    ForEach(filtered) {
                        BubbleCircle(bubble: $0)
                    }
                }
                .scrollIndicators(.hidden)
            }
            .onTapGesture {
                hide.toggle()
            }
        }
    }
    
    private func showPalette() {
        viewModel.secretary.palette(.show)
    }
    
    //MARK: -
    init(_ rank:Int? = nil) {
        let predicate:Predicate<Bubble>? = rank == nil ? nil : #Predicate<Bubble> { !$0.markedForDeletion && $0.rank == rank! }

        let sort = [
            SortDescriptor(\Bubble.favoriteDate, order: .reverse),
            SortDescriptor(\Bubble.rank, order: .reverse)
        ]
        
        _bubbles = Query(
            filter: nil, sort: sort, animation: .default
        )
    }
}

#Preview {
    BubbleList()
}

struct DragHintView:View {
    @AppStorage(HideOrdinary.key) private var hide = HideOrdinary()
    
    @State private var show = false
    
    var body: some View {
        ZStack {
            if show {
                label(title, subtitle)
            }
        }
        .onAppear {
            withAnimation(.default.delay(0.3)) {
                show = true
            }
        }
    }
    
    private func label(_ title:String, _ subtitle:String?) -> some View {
        Label(title, systemImage: "chevron.compact.down")
            .labelStyle(VStyle2(subTitle: subtitle))
            .font(.overlaySubTitle)
    }
    
    private var title:String {
        hide.ordinary ? "Show All" : "Favorites Only"
    }
    
    private var subtitle:String? {
        hide.userKnowsPullToHide ? nil : "Pull Down"
    }
}

///Hide Ordinary bubbles, show only favorites. It tracks how many times user hid bubbles
struct HideOrdinary:RawRepresentable {
    static let key = "hideOrdinary"
    
    public var rawValue = 0
    var ordinary:Bool { rawValue%2 != 0 ? true : false }
    var userKnowsPullToHide:Bool { rawValue > 5 }
    
    init() { //called when @AppStorage initialized
        self.rawValue = UserDefaults().integer(forKey: Self.key)
    }
    
    public init?(rawValue: Int) { //called on List.refreshable
        self.rawValue = rawValue
        UserDefaults().set(rawValue, forKey: Self.key)
    }
    
    mutating func toggle() {
        rawValue += 1
        UserDefaults().set(rawValue, forKey: Self.key)
    }
}

extension Image {
    static let lockScreen = Image("lockScreen")
    static let displayAlwaysON = Image(systemName: "sun.horizon.fill")
    static let displayDefault = Image(systemName: "sun.horizon")
}
