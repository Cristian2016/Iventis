//
//  AnimatableView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 15.10.2024.
//

import SwiftUI

struct AnimatableView<Content:View>: View {
    
    @State private var isTapped = false
    
    init(@ViewBuilder _ content: () -> Content, onTap: @escaping () -> ()) {
        self.content = content()
        self.onTap = onTap
    }
    
    private let content:Content
    private let onTap:() -> ()
    
    var body: some View {
        let scale = isTapped ? 0.8 : 1.0
        
        content
            .scaleEffect(x: scale, y: scale)
            .animation(.default, value: isTapped)
            .contentShape(.rect) //make whole area tappable
            .onTapGesture {
                isTapped = true
                onTap()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isTapped = false
                }
            }
    }
}
