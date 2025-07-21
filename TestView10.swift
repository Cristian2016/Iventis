//
//  TestView10.swift
//  EZ
//
//  Created by Cristian Lapusan on 28.05.2025.
//1  before frame and offset!!!

import SwiftUI

//two views to switch from
//which view to animate between the two

struct TestView10: View {
    @Namespace private var circle
    @State private var visible = true
    
    @State private var squareMoved = false
    
    var body: some View {
        VStack {
            if #available(iOS 26.0, *) {
                Button {
                    
                } label: {
                    Label("Web", systemImage: "globe")
                }
                .buttonStyle(.glassProminent)
            } else {
                // Fallback on earlier versions
            }

            ZStack {
                if visible {
                    Circle()
                        .matchedGeometryEffect(id: "circle", in: circle) //⚠️1
                        .frame(height: 80)
                    
                } else {
                    Circle()
                        .fill(.red)
                        .matchedGeometryEffect(id: "circle", in: circle)
                        .frame(height: 80)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .border(.red)
                        .offset(x: 50)
                }
            }
            .border(.blue)
            .onTapGesture {
                withAnimation {
                    visible.toggle()
                }
            }
            
            Rectangle()
                .frame(width: 80, height: 80)
                .frame(maxWidth: .infinity, alignment: alignment)
                .border(.red)
                .onTapGesture {
                    withAnimation {
                        squareMoved.toggle()
                    }
                }
        }
    }
    
    private var alignment:Alignment {
        squareMoved ? .trailing : .center
    }
}

#Preview {
    TestView10()
}
