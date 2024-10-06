//
//  BubbleList.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 25.10.2024.
//

import SwiftUI
import SwiftData
import MyPackage
import AppIntents //1 SiriTipView visible if AppShortcutsProvider implemented

struct BubbleList: View {
    @Environment(ViewModel.self) private var viewModel
    @AppStorage(HideOrdinary.key) private var hide = HideOrdinary()
    
    @Query private var bubbles:[Bubble]
    
    private var filteredBubbles:[Bubble] {
        if hide.ordinary {
            return bubbles.filter { $0.favoriteDate != nil }
        } else {
            return bubbles
        }
    }
    
    var body: some View {
        List {
            if bubbles.isEmpty { EmptyList() }
            
            Section {//favorite bubbles
                ForEach(filteredBubbles) { bubble in
                    let isFavorite = bubble.favoriteDate != nil
                    let background = isFavorite ? Color.background : .clear
                    
                    if !bubble.markedForDeletion {
                        ZStack {
                            NavigationLink(value: bubble) { }
                            BubbleCell(bubble: bubble)
                        }
                        .listRowBackground(background)
                    }
                }
                .listRowInsets(.init(top: 14, leading: 6, bottom: 14, trailing: 6))
            }
            
            //ordinary bubbles collapsed
            if hide.ordinary { ordinaryCircles }
        }
        .navigationDestination(for: Bubble.self) { DetailView(bubble: $0) }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(gradient)
        .toolbar {
            ToolbarItem { favButton }
            ToolbarItem { SleepDisplayButton() }
            ToolbarItem { PlusButton() }
        }
    }
    
    private var gradient: Gradient {
        .init(colors: [.background, .list])
    }
    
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
    
    private var ordinaryCircles:some View {
        Section {
            ScrollView(.horizontal) {
                HStack {
                    let filtered = bubbles.filter {
                        $0.favoriteDate == nil
                    }
                    ForEach(filtered) {
                        if !$0.markedForDeletion {
                            BubbleCircle(bubble: $0)
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }
            .onTapGesture {
                hide.toggle()
            }
        }
    }
    
    //MARK: -
    private func showPalette() {
        viewModel.secretary.pallete(.show)
    }
    
    //MARK: -
    init() {
        let descriptors1 = [
            SortDescriptor(\Bubble.favoriteDate, order: .reverse),
            SortDescriptor(\Bubble.rank, order: .reverse)
        ]
        
        _bubbles = Query(sort: descriptors1, animation: .default)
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
