//
//  FavBubbleList.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 16.09.2025.
//

import SwiftUI
import SwiftData

struct FavBubbleList: View {
    @Query private var favBubbles:[Bubble]

    var body: some View {
        ForEach(favBubbles) { bubble in
            ZStack {
                NavigationLink { } label: { }
                BubbleCell(bubble: bubble)
            }
            .listRowBackground(Color.background)
        }
    }

    init() {
        let predicate = #Predicate<Bubble> { $0.favoriteDate != nil }

        let sort = [
            SortDescriptor(\Bubble.favoriteDate, order: .reverse)
        ]

        _favBubbles = Query(filter: predicate, sort: sort)
    }
}

struct OrdinaryBubbleList: View {
    @Query private var bubbles:[Bubble]

    var body: some View {
        ForEach(bubbles) { bubble in
            ZStack {
                NavigationLink { } label: { }
                BubbleCell(bubble: bubble)
            }
            .listRowBackground(Color.clear)
        }
    }

    init() {
        let predicate = #Predicate<Bubble> { $0.favoriteDate == nil }

        let sort = [
            SortDescriptor(\Bubble.favoriteDate, order: .reverse)
        ]

        _bubbles = Query(filter: predicate, sort: sort)
    }
}

#Preview {
    FavBubbleList()
}
