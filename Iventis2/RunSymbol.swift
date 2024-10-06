//
//  RunSymbol.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 09.11.2024.
//1 redraw functionality

import SwiftUI
import SwiftData

struct RunSymbol: View {
    @Environment(\.verticalSizeClass) private var sizeClass
    var bubble:Bubble
    
    var body: some View {
        if bubble.updater.isRunning {
            let font = sizeClass == .regular ? Font.min : .max
            
            Image("run")
                .font(font)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    let bubble = Bubble(.stopwatch, .red)
    
    RunSymbol(bubble: bubble)
}
