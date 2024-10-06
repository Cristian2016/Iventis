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

struct SmallOverlayContainer<Content:View>: View {
    @Environment(\.verticalSizeClass) private var sizeClass
    
    var body: some View {
        ScrollView {
            VStack {
                Handle()
                content
            }
            .padding(10)
            .background { Overlay() }
            .containerRelativeFrame(.vertical)
        }
        .scrollClipDisabled()
        .scrollIndicators(.hidden)
        .refreshable { dragAction() }
        .frame(maxWidth: 400, maxHeight: 250)
        .padding([.leading, .trailing], 4)
    }
    
    init(@ViewBuilder content: () -> Content,
         dragAction: @escaping () -> ()) {
        
        self.content = content()
        self.dragAction = dragAction
    }
    
    //MARK: -
    private var content:Content
    private var dragAction:() -> ()
}

#Preview {
    SmallOverlayContainer { Rectangle() } dragAction: { }
}
