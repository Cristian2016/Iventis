//
//  DraggableView.swift
//  EZ
//
//  Created by Cristian Lapusan on 04.03.2025.
//

import SwiftUI
import MyPackage

struct XYDraggableView<Content:View>: View {
    @State private var offset = CGSize.zero
    
    var body: some View {
        content
            .offset(x: offset.width, y: offset.height)
            .highPriorityGesture(dragGesture)
    }
    
    init(@ViewBuilder _ content:() -> Content, action: (() -> ())? = nil) {
        self.content = content()
    }
    
    private let content:Content
    
    private var action:(() -> ())?
    
    private var dragGesture:some Gesture {
        DragGesture()
            .onChanged {
                offset = $0.translation
            }
            .onEnded {_ in 
                withAnimation(animation) {
                    offset = .zero
                }
            }
    }
    
    private let animation = Animation.bouncy(duration: 0.3, extraBounce: 0.2)
}

struct XDraggableView<Content:View>: View {
    @State private var xOffset = CGFloat.zero
    
    var body: some View {
        content
            .offset(x: xOffset)
            .highPriorityGesture(dragGesture)
    }
    
    init(@ViewBuilder _ content:() -> Content) {
        self.content = content()
    }
    
    private let content:Content
    
    private var dragGesture:some Gesture {
        DragGesture()
            .onChanged {
                xOffset = $0.translation.width
            }
            .onEnded { _ in
                withAnimation(.bouncy.delay(1.3)) {
                    xOffset = .zero
                }
            }
    }
}

struct YDraggableView<Content:View>: View {
    @State private var yOffset = CGFloat.zero
    let offsetLimit = CGFloat(100)
    @State private var stopDrag = false
    
    var body: some View {
        content
            .offset(y: yOffset)
            .highPriorityGesture(dragGesture)
    }
    
    init(@ViewBuilder _ content:() -> Content, action: @escaping () -> ()) {
        self.content = content()
        self.action = action
    }
    
    private let content:Content
    
    private let action:() -> ()
    
    private var dragGesture:some Gesture {
        DragGesture()
            .onChanged {
                guard !stopDrag else { return }
                
                let height = $0.translation.height
                
                guard abs(height) < offsetLimit else {
                    stopDrag = true
                    action()
                    return
                }
                
                yOffset = height
            }
            .onEnded { _ in
                withAnimation(.bouncy.delay(1.3)) {
                    yOffset = .zero
                    stopDrag = false //⚠️ it had to be reset
                }
            }
    }
}

struct DismissableXDraggableView<Content:View>: View {
    @State private var xOffset = CGFloat.zero
    let offsetLimit = CGFloat(150)
    @State private var stopDrag = false
    
    var body: some View {
        content
            .offset(x: xOffset)
            .gesture(dragGesture)
    }
    
    init(@ViewBuilder _ content:() -> Content, action: @escaping () -> ()) {
        self.content = content()
        self.action = action
    }
    
    private let content:Content
    
    private let action:() -> ()
    
    private var dragGesture:some Gesture {
        DragGesture()
            .onChanged {
                guard !stopDrag else { return }
                
                let width = $0.translation.width
                
                guard abs(width) < offsetLimit else {
                    stopDrag = true
                    action()
                    return
                }
                
                xOffset = width
            }
            .onEnded { _ in
                withAnimation(.bouncy.delay(1.3)) {
                    xOffset = .zero
                    stopDrag = false //⚠️ it had to be reset
                }
            }
    }
}

#Preview {
    XDraggableView {
        Color.red
            .aspectRatio(1.5, contentMode: .fit)
            .padding()
    }
}
