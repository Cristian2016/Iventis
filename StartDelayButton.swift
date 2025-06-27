//
//  StartDelayButton.swift
//  EZ
//
//  Created by Cristian Lapusan on 17.02.2025.
//

import SwiftUI
import MyPackage

///StartDelayButton
struct StartDelayButton: View {
    @Environment(\.verticalSizeClass) private var sizeClass
    @Environment(ViewModel.self) private var viewModel:ViewModel
    var bubble:Bubble
    let startDelay:StartDelay
    
    @State private var isVisible = false
    @State private var flash = false
    
    //startDelaySession.updater?.displayedDuration
    var body: some View {
        let transition:AnyTransition = bubble.settings.allowStartDelayButtonTransition ? .slide : .identity
        
        ZStack {
            if isVisible {
                XDraggableView {
                    HStack {
                        StartDelayButton
                        CancelButton
                    }
                    .buttonStyle(.bordered)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(10)
                    .fontWeight(.medium)
                    .background(.regularMaterial, in: .rect(cornerRadius: 20))
                    .environment(\.colorScheme, .dark)
                    .overlay { FlashView }
                }
                .transition(transition)
            }
        }
        .onAppear {
            withAnimation(.bouncy) {
                isVisible = true
                
                delayExecution(.now() + 0.1) {
                    bubble.settings.allowStartDelayButtonTransition = false
                }
            }
        }
    }
    
    @ViewBuilder
    private var FlashView:some View {
        if flash {
            if bubble.startDelay?.updater?.isRunning ?? false {
                Color.green
            } else {
                Color.red
            }
        }
    }
    
    private var StartDelayButton:some View {
        Button {
            toggle()
        } label: {
            label
        }
    }
    
    private var CancelButton:some View {
        Button {
            bubble.removeStartDelay()
            bubble.settings.allowStartDelayButtonTransition = true
            try? bubble.modelContext?.save()
        } label: {
            Label("Cancel", systemImage: "xmark")
                .labelStyle(.iconOnly)
                .foregroundStyle(.red)
                .frame(maxHeight: .infinity)
                .myDynamicFont() //30 or 50
        }
        .buttonBorderShape(.circle)
    }
    
    //MARK: - Lego
    private var label: some View {
        let display = startDelay.updater?.display ?? "Not Set"
        
        return HStack(alignment: .lastTextBaseline) {
            let text = startDelay.isRunning ? "Start in" : "Start Delay"
            Text(text)
                .font(.system(size: 24))
                .minimumScaleFactor(0.5)
                .lineLimit(2)
            
            Spacer()
            
            Text(display)
                .font(.system(size: fontSize))
                .minimumScaleFactor(0.1)
                .monospacedDigit()
                .layoutPriority(2)
            
            Text("sec")
                .font(.system(size: 24))
                .minimumScaleFactor(0.1)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .lineLimit(1)
    }
    
    private var fontSize:CGFloat {
        sizeClass == .regular ? CGFloat(50) :
        viewModel.secretary.path.isEmpty ? 85 : 180
    }
    
    private var color:Color {
        (startDelay.updater?.isRunning ?? true) ? Color.white : .blue
    }
    
    //MARK: -
    private func toggle() {
        flash = true
        
        delayExecution(.now() + 0.1) {
            flash = false
        }
        
        UserFeedback.singleHaptic(.heavy)
        
        viewModel.sdButtonToggle(startDelay)
        startDelay.updater?.toggle()
    }
    
    //MARK: -
    init?(startDelay:StartDelay?) {
        guard
            let startDelay,
                startDelay.updater?.display != "Not Set",
            let bubble = startDelay.bubble else { return nil }
        
        self.startDelay = startDelay
        self.bubble = bubble
    }
}
