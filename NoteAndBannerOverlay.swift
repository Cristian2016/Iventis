//
//  NoteAndBannerOverlay.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 28.06.2025.
//

import SwiftUI
import MyPackage

struct NoteAndBannerOverlay: View {
    @Environment(ViewModel.self) private var viewModel
    
    @State private var selectedTab = "notes"
    var bubble:Bubble
        
    var body: some View {
        TabView(selection: $selectedTab) {
            BubbleNotesOverlay(bubble)
                .tag("notes")
            
            CompactBubbleList(true)
                .tag("banner")
        }
        .onTapGesture {
            viewModel.secretary.stripOverlay()
        }
        .tabViewStyle(.page)
//        .transition(.scale(scale: 0.8, anchor: .leading))
    }
    
    init?(bubble:Bubble?) {
        guard let bubble else { return nil }
        self.bubble = bubble
    }
}

#Preview {
    NoteAndBannerOverlay(bubble: .init(.stopwatch, .red))
}
