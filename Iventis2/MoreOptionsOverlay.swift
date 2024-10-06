//
//  MoreOptionsOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 10.11.2024.
//

import SwiftUI
import MyPackage

struct MoreOptionsOverlay: View {
    var bubble:Bubble?
    
    let initialColor:Bubble.Color
    @State var selection:Bubble.Color?
    
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        AdaptableOverlay {
            Rectangle()
                .fill(.white)
                .frame(height: 100)
                .overlay {
                    Button {
                        viewModel.setStartDelay(of: bubble, by: -5)
                    } label: {
                        Text("Delay -5")
                    }
                }
        } bottom: {
            ColorsGrid(colorSelection: $selection)
        } dragAction: {
            dismiss()
        }
        .onChange(of: selection ?? .claret) { handle($1) }
    }
    
    init?(bubble: Bubble?) {
        guard let bubble = bubble else { return nil }
        self.bubble = bubble
        _selection = State(initialValue: bubble.color) 
        self.initialColor = bubble.color
    }
    
    func dismiss() {
        viewModel.secretary.moreOptions(.hide, for: nil)
    }
    
    func handle(_ newValue:Bubble.Color) {
        if initialColor != selection {
            viewModel.change(color: selection, for: bubble)
            dismiss()
        }
    }
}

#Preview {
    let bubble = Bubble(.stopwatch, .darkPurple)
    
    MoreOptionsOverlay(bubble: bubble)
        .environment(ViewModel.shared)
}
