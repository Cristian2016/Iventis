//
//  CountersOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.11.2024.
//

import SwiftUI
import MyPackage

struct CounterButtons: View {
    @Environment(ViewModel.self) private var viewModel
    
    private let bubbleColor:Bubble.Color
    private let createStopwatchAction:() -> ()
    private let createTimerAction:() -> ()
    
    private let buttonRadius = CGFloat(16)
    private let height = CGFloat(90)
    
    private let color:Color
    
    //MARK: -
    var body: some View {
        HStack {
            Button(action: createStopwatch) {
                label(name: "stopwatch")
            }
            
            Button(action: createTimer) {
                label(name: "timer")
            }
        }
        .foregroundStyle(.white)
        .font(.overlayTitle)
        .labelStyle(VStyle())
        .frame(height: height)
    }
    
    //MARK: -
    init(_ color:Bubble.Color,
         createStopwatchAction: @escaping () -> Void,
         action2: @escaping () -> Void) {
        
        self.bubbleColor = color
        self.color = Color(bubbleColor.name)
        self.createStopwatchAction = createStopwatchAction
        self.createTimerAction = action2
    }
    
    private func label(name:String) -> some View {
        color
            .cornerRadius(buttonRadius)
            .overlay {
                Label(name.capitalized, systemImage: name)
            }
    }
    
    private func createStopwatch() {
        UserFeedback.singleHaptic(.medium)
        createStopwatchAction()
    }
    
    private func createTimer() {
        UserFeedback.singleHaptic(.medium)
        createTimerAction()
    }
}

#Preview {
    CounterButtons(.red) { } action2: { }
        .environment(ViewModel.shared)
}
