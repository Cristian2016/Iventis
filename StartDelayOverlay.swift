//
//  DelayAndColorOverlay.swift
//  EZ
//
//  Created by Cristian Lapusan on 12.06.2025.
//

import SwiftUI

struct StartDelayOverlay: View {
    private let bubble:Bubble
    
    @Environment(ViewModel.self) private var viewModel
    
    private let initialColor:Bubble.Color
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    @State private var chosenStartDelay = 0
    @State private var chosenColor:Bubble.Color?
    
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }
    
    //MARK: -
    var body: some View {
        AdaptableOverlay1 {
            VStack {
                Handle()
                CapsuleTitle(bubble: bubble)
                StartDelayDisplay(bubble: bubble, $chosenStartDelay)
                
                if !isPortrait {
                    Text("Drag panel down to save. Long tap display to clear.")
                        .foregroundStyle(.secondary)
                        .font(.body)
                        .padding(.horizontal)
                }
            }
        } bottom: {
            ColorPalette(selectedColor: $chosenColor)
        } dragAction: {
            viewModel.secretary.controlOverlay(.dismiss)
        }
        .onChange(of: chosenColor) { _, newColor in
            userChose(newColor)
        }
        .padding(.vertical)
    }
    
    //MARK: -
    func dismiss() { viewModel.secretary.moreOverlay(.dismiss) }
    
    func userChose(_ newColor:Bubble.Color?) {
        guard newColor != initialColor else { return }
        
        viewModel.change(color: newColor, for: bubble)
        dismiss()
    }
    
    private var hints:[LocalizedStringKey] {
        ["Drag panel to save.", "Long tap delay to delete"]
    }
    
    init?(bubble:Bubble?) {
        guard let bubble else { return nil }
        
        self.bubble = bubble
        _chosenColor = State(initialValue: bubble.color)
        self.initialColor = bubble.color
    }
}

extension StartDelayOverlay {
    struct CapsuleTitle: View {
        private let bubble:Bubble
        private let bubbleColor:Bubble.Color
        
        var body: some View {
            let color = Color(bubbleColor.name)
            let content:LocalizedStringKey = bubble.isTimer ? "\(Image.timer) \(bubble.initialClock.hms)" : "\(Image.stopwatch) Stopw"
            
            Text(content)
                .font(.system(size: 35))
                .fontWeight(.medium)
                .foregroundStyle(bubbleColor.fontColor)
                .padding(.init(top: 4, leading: 4, bottom: 4, trailing: 8))
                .background(background(color))
        }
        
        @ViewBuilder
        private func background(_ color:Color) -> some View {
            if bubbleColor == .siri {
                Capsule()
                    .strokeBorder(.primary, lineWidth: 2)
            } else {
                Capsule().fill(color)
            }
        }
        
        //MARK: -
        init?(bubble: Bubble?) {
            guard let bubble else { return nil }
            
            self.bubble = bubble
            self.bubbleColor = bubble.color
        }
    }
}

//#Preview {
//    DelayAndColorOverlay()
//}
