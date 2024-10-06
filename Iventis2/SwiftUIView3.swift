//
//  SwiftUIView3.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 20.10.2024.
//

import SwiftUI

struct CScrollView<Content:View> : View {
    @ViewBuilder private var content:Content
    
    var body: some View {
        ScrollView {
            content
        }
    }
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
}

struct SwiftUIView3: View {
    var body: some View {
        CScrollView {
            Grid {
                ForEach(0..<5) { index in
                    Button {
                        print("ok")
                    } label: {
                        Text("Great")
                    }
                }
            }
            .buttonStyle(GridDigit())
            .aspectRatio(1.0, contentMode: .fit)
        }
    }
}

#Preview {
    SwiftUIView3()
}
