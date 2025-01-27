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
    
    private let padding = CGFloat(6)
    
    var body: some View {
        let color = Color(bubbleColor.name)
        
        text
            .font(.system(size: 34))
            .minimumScaleFactor(0.1)
            .fontWeight(.medium)
            .foregroundStyle(bubbleColor.fontColor)
            .padding(.trailing, padding)
            .padding(.vertical, 2)
            .padding(.horizontal, 4)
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
                guard let bubble else { return nil }
                
                self.bubbleColor = bubble.color
                self.kind = !bubble.isTimer ? "stopwatch" : "timer"
                self.title = bubble.note ?? bubble.color.displayName
                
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
            Text("\(image) \(title)")
        }
    }
}


extension CapsuleTitle {
    enum Source {
        case bubble(Bubble?)
        case palette(Bubble.Color?)
        case create(Bubble.Color?)  
    }
}

//#Preview {
//    CapsuleTitle()
//}
