//
//  PlusButton.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 03.11.2024.
//

import SwiftUI

struct PlusButton: View {
    @Environment(ViewModel.self) private var viewModel
    @AppStorage(.Key.showPlusButton) private var showPlusButton = true
    
    var body: some View {
        if showPlusButton {
            Button(action: showPalette) {
                Label("New Counter", systemImage: "plus")
                    .padding()
                    .background(.thickMaterial, in: .circle)
                    .labelStyle(.iconOnly)
            }
        }
    }
    
    private func showPalette() {
        viewModel.secretary.pallete(.show)
    }
}

#Preview {
    PlusButton()
        .environment(ViewModel.shared)
}
