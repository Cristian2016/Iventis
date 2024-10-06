//
//  TestView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 22.10.2024.
//

import SwiftUI

struct TestView: View {
    @State var isLongPressed = false
    @State var isTapped = false
    
    var body: some View {
        let textTitle = isTapped ? "Tapped" : "Not Tapped"
        let title = isLongPressed ? "Pressed" : "Hi there"
        
        VStack {
            Text(textTitle)
            
            Button(title) {
                isTapped.toggle()
            }
            .tint(.green)
            .buttonStyle(.bordered)
            .highPriorityGesture(LongPressGesture().onEnded({ _ in
                isLongPressed.toggle()
            }))
        }
    }
}

#Preview {
    TestView()
}

