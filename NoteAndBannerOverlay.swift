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
        BubbleNotesSheet(bubble)
            .onTapGesture {
                viewModel.secretary.stripOverlay()
            }
    }
    
    init?(bubble:Bubble?) {
        guard let bubble else { return nil }
        self.bubble = bubble
    }
}

#Preview {
    NoteAndBannerOverlay(bubble: .init(.stopwatch, .red))
}
