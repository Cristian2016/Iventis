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

struct Texts:View {
    @State private var replace = false
    
    var body: some View {
        let text = replace ? text2 : text1
        
        Text(text)
            .contentTransition(.symbolEffect(.replace))
            .onAppear {
                withAnimation(.bouncy.delay(3.0)) { replace.toggle() }
            }
    }
    
    private let text1:LocalizedStringKey
    private let text2:LocalizedStringKey
    
    init(_ text1: LocalizedStringKey, _ text2: LocalizedStringKey) {
        self.text1 = text1
        self.text2 = text2
    }
}

struct RotatingLabels<Source:View, Destination:View>: View {
    @State var isDestinationVisble = false
    
    var body: some View {
        HStack {
            if !isDestinationVisble {
                sourceContent
            } else {
                destinationContent
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .onAppear {
            hideVanishingView()
        }
    }
    
    private var sourceContent:Source
    private var destinationContent:Destination
    
    init(@ViewBuilder _ vanish: () -> Source,
         @ViewBuilder _ content: () -> Destination) {
        
        self.sourceContent = vanish()
        self.destinationContent = content()
    }
    
    private func hideVanishingView() {
        withAnimation(.spring(duration: 1.5).delay(1.5)) {
            isDestinationVisble = true
        }
    }
}
