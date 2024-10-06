//
//  VanishingLabel.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 21.10.2024.
//

import SwiftUI

struct VanishingLabel<Content:View>: View {
    @State private var show = true
    
    var body: some View {
        if show {
            content
                .onAppear {
                    withAnimation(.default.delay(2.5)) {
                        show = false
                    }
                }
                .transition(.scale.combined(with: .opacity))
        }
    }
    
    @ViewBuilder var content:Content
}

#Preview {
    VanishingLabel { Text("Hi baby") }
}
