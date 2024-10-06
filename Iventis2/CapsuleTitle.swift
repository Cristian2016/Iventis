//
//  CapsuleTitle.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 20.10.2024.
//

import SwiftUI

struct CapsuleTitle: View {
    private let bubbleColor:Bubble.Color
    private let title:String
    private let kind:String
    
    private let fontSize = CGFloat(34)
    private let padding = CGFloat(4)
    
    var body: some View {
        let color = Color(bubbleColor.name)
        let fontColor = bubbleColor == .siri ? Color.primary : .white
        
        text
            .font(.system(size: fontSize, weight: .medium))
            .foregroundStyle(fontColor)
            .padding(padding)
            .padding(.trailing, padding)
            .background(background(color))
    }
    
    @ViewBuilder
    private func background(_ color:Color) -> some View {
        if bubbleColor == .siri {
            Capsule()
                .strokeBorder(.primary, lineWidth: 2)
        } else {
            Capsule().fill(color)
        }
    }
    
    init?(_ source: Source) {
        switch source {
            case .bubble(let bubble):
                self.bubbleColor = bubble.color
                self.kind = !bubble.isTimer ? "stopwatch" : "timer"
                self.title = bubble.color.displayName
                
            case .palette(let bubbleColor):
                guard let bubbleColor else { return nil }
                
                self.bubbleColor = bubbleColor
                self.kind = "timer"
                self.title = bubbleColor.displayName
                
            case .create(let bubbleColor):
                guard let bubbleColor else { return nil }
                
                self.bubbleColor = bubbleColor
                self.kind = "unknown"
                self.title = bubbleColor.displayName
        }
    }
    
    @ViewBuilder
    private var text:some View {
        if kind == "unknown" {
            Text("\(bubbleColor.displayName)")
        } else {
            let image = Image(systemName: kind)
            Text("\(image) \(bubbleColor.displayName)")
        }
    }
}


extension CapsuleTitle {
    enum Source {
        case bubble(Bubble)
        case palette(Bubble.Color?)
        case create(Bubble.Color?)
    }
}

//#Preview {
//    CapsuleTitle()
//}
