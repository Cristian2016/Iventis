//
//  VanishingHintView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 21.10.2024.
//

import SwiftUI

///shows as little text as possible
struct VanishingHintView<Content:View>: View {
    @Binding var show:Bool
    
    var body: some View {
        HStack {
            if show {
                vanish
                    .transition(.scale.combined(with: .opacity))
            }
            content
        }
        .onAppear { hideVanishingView() }
    }
    
    private var vanish:Content
    private var content:Content
    
    init(show: Binding<Bool>,
         @ViewBuilder _ vanish: () -> Content,
         @ViewBuilder _ content: () -> Content) {
        
        _show = show
        self.vanish = vanish()
        self.content = content()
    }
    
    private func hideVanishingView() {
        withAnimation(.spring(duration: 0.6, bounce: 0.6).delay(4)) {
            show = false
        }
    }
}

#Preview {
    VanishingHintView(show: .constant(true))
    {Text("Timer")} _: {Text("Duration")}
}
