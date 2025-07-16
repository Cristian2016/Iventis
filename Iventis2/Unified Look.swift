//
//  Unified Look.swift
//  Timers (iOS)
//
//  Created by Cristian Lapusan on 08.12.2023.
//

import SwiftUI
import MyPackage

//MARK: - Unified Look
//the entire app must have a unified look, ex: opacity for overlays should be the same, font should be consistent and so on
extension Double {
    struct Opacity {
        static let overlay = 0.2 //0.12
        static let opaque = 1.0
        static let blury = 4.0
    }
}

extension EdgeInsets {
    static let bubbleList = Self(top: 14, leading: 6, bottom: 14, trailing: 6)
}

extension Font {
    static let emptyViewTitle = Font.system(size: 26, weight: .bold) //40
    static let overlayTitle = Font.system(size: 40, weight: .bold) //40
    static let minOverlayTitle = Font.system(size: 22, weight: .medium)
    static let help = Font.system(size: 18, weight: .medium)
    
    static let overlaySubTitle = Font.system(size: 24)
    
    static let gridDigit = Font.system(size: 30, weight: .medium, design: .rounded)
    
    static let overlayCheckmark = Font.system(size: 30, weight: .medium)
    
    static let min = Font.system(size: 20)
    static let max = Font.system(size: 40)
}
 
extension CGFloat {
    struct Overlay {
        static let height = CGFloat(450) //550
        static let displayHeight = CGFloat(60.0)
        static let padding = CGFloat(2)
        
        static let minutesGridHeight = CGFloat(212)
        
        static let width = CGFloat(370)

        static let cornerRadius = CGFloat(30)

        private init() {  }
    }
    
    static let cellBorderRadius = CGFloat(20)
    static let cellBorderWidth = CGFloat(4)
    
    static let textBackgroundHeight = CGFloat(50)
    static let textSize = CGFloat(28)
    static let textSizeBig = CGFloat(32)
}

struct Overlay: View {
    private let color:Color
    
    var body: some View {
        RoundedRectangle(cornerRadius: .Overlay.cornerRadius)
            .fill(color)
            .onTapGesture { }
    }
    
    init(_ color:Color = .overlayBackground) {
        self.color = color
    }
}

extension Font {
//    static let displayFont = Font.system(size: 65, design: .rounded)
    static let digitFont = Font.system(size: 33, design: .rounded)
}
