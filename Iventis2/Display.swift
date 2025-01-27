//
//  BubbleCellDisplay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 25.01.2025.
//

import SwiftUI
import MyPackage
import SwiftData

extension BubbleCell {
    struct Display: View {
        @Environment(\.verticalSizeClass) private var verticalClass
        @Environment(\.colorScheme) private var colorScheme
        
        @Environment(ViewModel.self) private var viewModel
        
        var bubble:Bubble
        
        var body: some View {
            Digits
                .task {
                    await viewModel.willAppear(bubble)
                }
                .willEnterForeground {
                    viewModel.willEnterForeground(bubble)
                }
        }
        
        //MARK: -
        private var Digits:some View {
            Text(bubble.updater.display)
                .font(.system(size: fontSize, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(bubble.color.fontColor)
                .padding()
                .background { background }
                .layoutPriority(1)
        }
        
        private var background:some View {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(bubble.color.name))
                .strokeBorder(.tertiary, lineWidth: 2)
        }
        
        //use this for backrground.strokeBorder
        private var shapeStyle:some ShapeStyle {
            colorScheme == .dark ? .primary : .tertiary
        }
        
        private var fontSize:CGFloat {
            verticalClass == .regular ? CGFloat(50) : 90
        }
    }
    
    enum Look {
        case regular
        case min //hidden ordinary bubbles
        case max //detailView landscape
    }
}

struct MaxBubbleCell:View {
    @Environment(ViewModel.self) private var viewModel:ViewModel
    @Environment(\.scenePhase) private var phase
    
    @State private var showInfo = false
    
    var bubble:Bubble
    
    var body: some View {
        let fontColor = bubble.color.fontColor
        
        ZStack {
            Color(bubble.color.name)
            
            Text(bubble.updater.display)
                .foregroundStyle(fontColor)
                .lineLimit(1)
                .monospacedDigit()
                .font(.system(size: 260, weight: .semibold, design: .rounded))
                .minimumScaleFactor(0.1)
                .padding([.leading, .trailing], 30)
                .onTapGesture { handleTap() }
        }
        .ignoresSafeArea(edges: [.bottom, .leading, .trailing])
        .onLongPressGesture {
            viewModel.closeSession(of: bubble)
        }
        .navigationTitle(title)
        .overlay {
            if !bubble.updater.isRunning && bubble.state != .timerIsDone {
                fontColor.opacity(0.6)
                    .frame(height: 30)
            }
        }
        .overlay {
            StartDelayButton(startDelay: bubble.startDelay)
        }
    }
    
    private var title:String {
        bubble.isTimer ? bubble.initialClock.hms : bubble.color.displayName
    }
    
    private func handleTap() {
        UserFeedback.singleHaptic(.medium)
        
        viewModel.toggle(bubble)
        bubble.updater.toggle() //2.1
    }
}
