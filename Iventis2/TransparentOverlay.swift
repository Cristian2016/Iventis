//
//  TransparentOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 19.10.2024.
//

import SwiftUI

///Black.opacity(0.2)
struct TransparentOverlay: View {
    @Environment(ViewModel.self) private var viewModel
    
    var body: some View {
        if !viewModel.secretary.overlays.isEmpty {
            Color.black.opacity(.Opacity.overlay)
                .ignoresSafeArea() //4
                .onTapGesture { viewModel.secretary.stripOverlay() }
        }
    }
}
