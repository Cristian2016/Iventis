//
//  ContentView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//

import SwiftUI
import SwiftData

struct ViewHierarchy: View {
    @Environment(ViewModel.self) private var viewModel
    
    var body: some View {
        @Bindable var secretary = viewModel.secretary //⚠️
        
        NavigationStack(path: $secretary.path) {
            BubbleList(secretary.bubbleListFilter)
                .navigationTitle(Text("")) //hides text on backButton
                .navigationBarTitleDisplayMode(.inline)
        }
        .overlay {
            TransparentOverlay(!secretary.overlays.isEmpty)
            PaletteOverlay(secretary.paletteShows)
            NoteAndBannerOverlay(bubble: secretary.notesBubble)
            ControlOverlay(bubble: secretary.controlOverlayBubble)
            DelayAndColorOverlay(bubble: secretary.moreOverlayBubble)
            LapNotesOverlay(secretary.notesLap)
        }
    }
}
