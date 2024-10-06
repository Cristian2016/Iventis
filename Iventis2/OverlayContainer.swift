//
//  OverlayScroll.swift
//  Timers (iOS)
//
//  Created by Cristian Lapusan on 09.12.2023.
//1 on iPad if the width is too thin, it should have padding
//2 disable animation
//3 places view in the middle of scrollView
//4 ⚠️ if put on ZStack it will not move view if textfield shows

import SwiftUI
import MyPackage

struct OverlayContainer<Content:View>: View {
    @Environment(\.verticalSizeClass) private var sizeClass
    
    var body: some View {
        let width = sizeClass == .regular ? CGFloat(400) : 700
        let height = sizeClass == .regular ? CGFloat(450) : 330
        
        ScrollView {
            content
                .containerRelativeFrame(.vertical) //3
                .padding(10)
                .background { Overlay() }
        }
        .scrollClipDisabled()
        .frame(maxWidth: width, maxHeight: height)
        .scrollIndicators(.hidden)
        .refreshable { dragAction() }
        .padding(2)
        .transition(.move(edge: transition))
    }
    
    init(transition: Edge = .leading,
         @ViewBuilder content: () -> Content,
         dragAction: @escaping () -> ()) {
        
        self.transition = transition
        self.content = content()
        self.dragAction = dragAction
    }
    
    //MARK: -
    private var content:Content
    private var dragAction:() -> ()
    private var transition: Edge
}

#Preview {
    OverlayContainer { } dragAction: { }
}
