//
//  DelayAndColorOverlay.swift
//  EZ
//
//  Created by Cristian Lapusan on 12.06.2025.
//

import SwiftUI
import MyPackage

struct StartDelayView: View {
    private var bubble:Bubble

    @State private var chosenStartDelay = 0

    //MARK: -
    var body: some View {
        StartDelayDisplay(bubble: bubble, $chosenStartDelay)
    }

    //MARK: -
    init?(bubble:Bubble?) {
        guard let bubble else { return nil }
        
        self.bubble = bubble
        
        let value = Int(bubble.startDelay?.initialClock ?? 0.0)
        _chosenStartDelay = State(initialValue: value)
    }
}

//#Preview {
//    DelayAndColorOverlay()
//}
