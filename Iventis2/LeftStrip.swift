//
//  LeftStrip.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 25.10.2024.
//

import SwiftUI

///user swipes right from screen edge and Palette is presented
struct LeftStrip: View {
    @Environment(ViewModel.self) private var viewModel

    // MARK: -
    var body: some View {
        Color.clear
            .frame(width: 40)
            .contentShape(.rect) //use if color clear otherwise gesture will not work
            .ignoresSafeArea()
            .gesture(
                DragGesture(minimumDistance: 1)
                    .onEnded { _ in
                        viewModel.secretary.pallete(.show)
                    }
            )
    }
}
