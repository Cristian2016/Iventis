//
//  SwipeActionView.swift
//  EZ
//
//  Created by Cristian Lapusan on 19.02.2025.
//

import Foundation
import SwiftUI
import MyPackage

struct HSwipeActionView<Content:View>:View {
    @State private var xOffset = CGFloat.zero
    @State private var isDragAllowed = true
    
    private let xOffsetLimit = CGFloat(120)
    
    var body: some View {
        ZStack {
            content
                .background(.overlayBackground, in: .rect(cornerRadius: 8))
                .offset(x: xOffset)
                .highPriorityGesture(dragGesture)
                .background {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(innerShadowFill)
                        .padding(4)
                        .overlay(alignment: .trailing) {
                            clearLabel
                        }
                        .overlay(alignment: .leading) {
                            clearLabel
                        }
                }
        }
    }
    
    private var clearLabel:some View {
        Label("Clear", systemImage: "xmark")
            .foregroundStyle(.red)
            .myFont()
            .labelStyle(VStyle())
            .padding()
    }
    
    private var dragGesture:some Gesture {
        DragGesture(minimumDistance: 30)
            .onChanged { value in
                guard isDragAllowed else { return }
                
                if xOffsetLimit > abs(value.translation.width) {
                    xOffset = value.translation.width
                } else {
                    isDragAllowed = false
                    UserFeedback.singleHaptic(.light)
                    action()
                }
            }
            .onEnded { value in
                withAnimation(.spring) {
                    xOffset = 0.0
                }
                isDragAllowed = true
            }
    }
    
    private let innerShadowFill:some ShapeStyle = Color.swipeActionBackground.shadow(.inner(color: .black.opacity(0.2), radius: 4, x: 2, y: 2))
    
    private let content:Content
    private let action: () -> ()
    
    //MARK: -
    init(@ViewBuilder _ content: () -> Content,
         action: @escaping () -> ()) {
        
        self.content = content()
        self.action = action
    }
}

#Preview {
    HSwipeActionView {
        RoundedRectangle(cornerRadius: 10)
    } action: {
        
    }
}
