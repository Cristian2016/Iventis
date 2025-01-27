//
//  PlusButton.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 03.11.2024.
//

import SwiftUI

struct PlusButton: View {
    @AppStorage(.Storage.showPlusButton) private var showPlusButton = true
    @Environment(ViewModel.self) private var viewModel
    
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
        viewModel.secretary.palette(.show)
    }
}

#Preview {
    PlusButton()
        .environment(ViewModel.shared)
}
