//
//  FlexibleOverlay1.swift
//  Easy Cal
//
//  Created by Cristian Lapusan on 19.06.2025.
//

import SwiftUI

struct FlexibleOverlay1: View {
    @Environment(ViewModel.self) private var viewModel
    @State private var selectedColor:Bubble.Color? = .red
    
    var body: some View {
        ColorPalette(selectedColor: $selectedColor)
            .frame(height: 220)
            .safeAreaInset(edge: .top) {
                HeaderView(content: .palette)
                    .padding(.vertical)
                    .background(.regularMaterial)
            }
            .clipShape(.rect(cornerRadius: 30))
            .padding()
    }
}

#Preview {
    FlexibleOverlay1()
        .environment(ViewModel.shared)
}
