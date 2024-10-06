//
//  AnimatableColor.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 08.10.2024.
//

import SwiftUI
import MyPackage

struct AnimatableColor: View {
    @State private var tapped = false
    
    private let action:() -> ()
    private let color:Color
    
    var body: some View {
        let opacity = tapped ? 0.7 : CGFloat(1.0)
        
        color
            .opacity(opacity)
            .onTapGesture {
                UserFeedback.singleHaptic(.medium)
                action()
                
                tapped = true
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    tapped = false
                }
            }
    }
    
    init(_ color: Color,
         action: @escaping () -> Void) {
        
        self.action = action
        self.color = color
    }
}
