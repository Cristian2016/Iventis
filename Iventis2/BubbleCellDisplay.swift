//
//  BubbleCellDisplay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 25.01.2025.
//

import SwiftUI
import MyPackage

struct BubbleCellDisplay: View {
    @Environment(\.verticalSizeClass) private var verticalClass
    var bubble:Bubble
    
    var body: some View {
        let fontSize = verticalClass == .regular ? CGFloat(50) : 85
        
        let hr = bubble.updater.h
        let min = bubble.updater.m
        let sec = bubble.updater.s
        
        HStack(spacing: 0) {
            Text("\(hr)")
                .minimumScaleFactor(0.1)
            Text("\(min)")
            Text("\(sec)")
        }
        .font(.system(size: fontSize, design: .rounded))
        .monospacedDigit()
        .lineLimit(1)
        .foregroundStyle(bubble.color == .siri ? .black : .white)
        .padding()
        .background { background }
        .layoutPriority(1)
    }
    
    private var background:some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color(bubble.color.name))
            .strokeBorder(.tertiary, lineWidth: 2)
        //.compositingGroup()
        //.standardShadow()
    }
    
}

extension BubbleCell {
    enum Look {
        case regular
        case min //hidden ordinary bubbles
        case max //detailView landscape
    }
}

struct MaxBubbleCell:View {
    @Environment(ViewModel.self) private var viewModel:ViewModel
    @Environment(\.scenePhase) private var phase
    
    var bubble:Bubble
    
    var body: some View {
        let hr = bubble.updater.h
        let min = bubble.updater.m
        let sec = bubble.updater.s
        
        ZStack {
            Color(bubble.color.name)
            
            HStack {
                HStack(spacing: 0) {
                    Text("\(hr)")
                    Text("\(min)")
                    Text("\(sec)")
                }
                .minimumScaleFactor(0.1)
                .lineLimit(1)
                .monospacedDigit()
                .font(.system(size: 260, weight: .semibold, design: .rounded))
                .foregroundStyle(bubble.color == .siri ? .black : .white)
            }
        }
        .ignoresSafeArea(edges: [.bottom, .leading, .trailing])
        .onTapGesture { handleTap() }
        .onLongPressGesture {
            viewModel.closeSession(of: bubble)
        }
        .task { @MainActor in
            await refreshAndKill()
        }
        .onChange(of: phase) {
            let returnsFromBackground = $0 == .background && $1 == .inactive
            
            if returnsFromBackground {
                Task {@MainActor in
                    await refreshAndKill()
                }
            }
        }
        .toolbar {
            SleepDisplayButton()
        }
        .navigationTitle(title)
        .overlay {
            if !bubble.updater.isRunning && bubble.state != .killed {
                Color.white.opacity(0.6)
                    .frame(height: 30)
            }
        }
    }
    
    private var title:String {
        bubble.isTimer ? bubble.initialClock.hms : bubble.color.displayName
    }
    
    private func refreshAndKill() async {
        /*
         1 check if it's an overdue timer
         2 refresh bubble.timeComponents
         3 kill timer if overdue
         */
                
        let (isOverdue, date) = await ViewModel.shared.isOverdue(bubble) //1
        
        bubble.updater.refresh(isOverdue) //2
        
        if isOverdue {
            await ViewModel.shared.killTimer(bubble, at: date) //3
        }
    }
    
    private func handleTap() {
        UserFeedback.singleHaptic(.medium)
        
        viewModel.toggle(bubble)
        bubble.updater.toggle() //2.1
    }
    
    init(bubble: Bubble) {
        self.bubble = bubble
        print("MaxCell init")
    }
}
