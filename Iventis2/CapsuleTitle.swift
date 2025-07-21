//
//  CapsuleTitle.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 20.10.2024.
//

import SwiftUI
import MyPackage

struct CapsuleTitle: View {
    @State private var showPopover = false

    private let bubbleColor:Bubble.Color
    let initialTitle:String
    private let kind:String

    @State private var toggleText = false

    private let source:Source

    private var bubble:Bubble?

    private let padding = CGFloat(6)

    private var describe:LocalizedStringKey {
        if let bubble {
            """
'\(bubble.displayName)' counter 
Current run mode: \(bubble.kind.describeLong) 
Activity: ^[\(bubble.sessionCount) session](inflect: true)
Color: \(bubble.color.displayName)
"""
        } else {
            "Run the counter as a stopwatch or timer. To change run modes: Swipe left on the counter > Choose 'Control' > 'Run Mode'."
        }
    }

    var body: some View {
        let color = Color(bubbleColor.name)
        let image = Image(systemName: kind)

        HStack {
            if kind != "info.circle" {
                image
            }

            Text(title)
        }
        .contentTransition(.numericText())
        .font(.title)
        .fontWeight(.medium)
        .foregroundStyle(bubbleColor.fontColor)
        .padding(.init(top: 4, leading: 10, bottom: 4, trailing: 10))
        .background(background(color))
        .onAppear {
            delayExecution(.now() + 2.0) {
                withAnimation(.default) {
                    toggleText.toggle()
                }
            }
        }
        .onTapGesture {
            showPopover.toggle()
        }
        .popover(isPresented: $showPopover) {
            PopoverView(content: .init(body: describe))
        }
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
        self.source = source

        switch source {
            case .bubble(let bubble):
                guard let bubble else { return nil }

                self.bubble = bubble

                self.bubbleColor = bubble.color
                self.kind = !bubble.isTimer ? "stopwatch" : "timer"
                let title = bubble.note ?? bubble.color.displayName
                self.initialTitle = title

            case .palette(let bubbleColor):
                guard let bubbleColor else { return nil }
                
                self.bubbleColor = bubbleColor
                self.kind = "info.circle"
                self.initialTitle = bubbleColor.displayName
        }
    }

    private var title:String {
        toggleText ? bubble?.kind.describe ?? initialTitle : initialTitle
    }
}


extension CapsuleTitle {
    enum Source {
        case bubble(Bubble?)
        case palette(Bubble.Color?)
    }
}

//#Preview {
//    CapsuleTitle()
//}
