//
//  Overlay.swift
//  Test10
//
//  Created by Cristian Lapusan on 16.05.2025.
//

import SwiftUI

struct SheetOverlay<Content:View>: View {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    private var height:CGFloat {
        verticalSizeClass == .regular ? 350 : 300
    }
    
    private var maxWidth:CGFloat {
        verticalSizeClass == .regular ? 400 : .infinity
    }
    
    var body: some View {
        VStack {
            content
                .presentationBackground(.clear)
                .presentationCornerRadius(30)
                .presentationDetents([.fraction(0.80)])
                .padding(10)
                .background(Overlay())
                .frame(height: height)
                .frame(maxWidth: maxWidth)
                .padding(4)
                .onTapGesture {
                    //⚠️ blocks dismiss action
                }
            
            Spacer()
        }
        .contentShape(.rect)
        .onTapGesture {
            dismiss()
        }
    }
    
    private let content:Content
    private let dismiss:() -> ()
    
    init(@ViewBuilder _ content: () -> Content, dismiss: @escaping () -> ()) {
        self.content = content()
        self.dismiss = dismiss
    }
}

#Preview {
    SheetOverlay {
        
    } dismiss: {
        
    }
}
