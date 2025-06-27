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
            .interceptsGestures()
            .ignoresSafeArea()
            .gesture(
                DragGesture(minimumDistance: 1)
                    .onEnded { value in
                        let translation = value.translation
                        
                        let xDelta = translation.width
                        let yDelta = translation.height
                        
                        viewModel.secretary.transition =
                        transition(x: xDelta, y: yDelta)
                        
                        viewModel.secretary.palette(.show)
                    }
            )
    }
    
    private func transition(x:CGFloat, y:CGFloat) -> Edge {
        if abs(x) > abs(2 * y) {
            return x > 0 ? .leading : .trailing
        }
        
        if abs(y) > abs(2 * x) {
            return y > 0 ? .top : .bottom
        }
        
        return .leading
    }
}
