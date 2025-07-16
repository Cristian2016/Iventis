//
//  DelayAndColorOverlay.swift
//  EZ
//
//  Created by Cristian Lapusan on 12.06.2025.
//

import SwiftUI
import MyPackage

struct DelayAndColorOverlay: View {
    @AppStorage(.Key.showBottomHint) private var showBottomHint = true
    private var bubble:Bubble
    
    @Environment(ViewModel.self) private var viewModel
    
    private let initialColor:Bubble.Color
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    @State private var expandText = false

    @State private var chosenStartDelay = 0
    @State private var chosenColor:Bubble.Color?
    
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }

    //MARK: -
    var body: some View {
        let isPortrait = isPortrait

        SegmentedOverlay {
            VStack {
                Handle()
                CapsuleTitle(.bubble(bubble))
                StartDelayDisplay(bubble: bubble, $chosenStartDelay)

                if !isPortrait {
                    Text("Drag panel down to save. Long tap display to clear.")
                        .lineLimit(expandText ? nil : 1)
                        .foregroundStyle(.secondary)
                        .font(.body)
                        .padding(.horizontal)
                        .onTapGesture {
                            withAnimation {
                                expandText.toggle()
                            }
                        }
                }
            }
        } bottom: {
            VStack {
                Text("Counter Color")
                    .foregroundStyle(.secondary)
                    .font(.caption)

                ColorPalette(selectedColor: $chosenColor)
                    .clipShape(.rect(cornerRadius: 30))
            }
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
        
        let value = Int(bubble.startDelay?.initialClock ?? 0.0)
        _chosenStartDelay = State(initialValue: value)
        
        self.initialColor = bubble.color
    }
}

//#Preview {
//    DelayAndColorOverlay()
//}
