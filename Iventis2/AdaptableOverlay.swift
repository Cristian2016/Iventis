//
//  AdaptableOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 07.11.2024.
//

import SwiftUI

///has two parts" Top and Bottom, which, if view rotates, become left and right
struct AdaptableOverlay<Top:View, Bottom:View>:View {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(ViewModel.self) private var viewModel
    @AppStorage(.Key.bigHeaders) private var bigHeaders = true
    
    private let kind:Kind
    
    var body: some View {
        let portrait = self.portrait
        let width = portrait ? CGFloat(400) : 700
        let height = portrait ? CGFloat(380) : 260
        
        ScrollView {
            VStack {
                Handle()
                layout {
                    top.frame(minWidth: 300)
                    bottom
                }
            }
            .containerRelativeFrame(.vertical) //3
            .padding(10)
            .background { Overlay() }
        }
        .scrollClipDisabled()
        .frame(maxWidth: width, maxHeight: height)
        .scrollIndicators(.hidden)
        .refreshable { dragAction() }
        .padding(2)
        .transition(.move(edge: transition))
    }
    
    //MARK: -
    init(transition: Edge = .leading,
         _ kind:Kind = .palette,
         @ViewBuilder top: () -> Top,
         @ViewBuilder bottom: () -> Bottom,
         dragAction: @escaping () -> ()) {
        
        self.transition = transition
        self.top = top()
        self.bottom = bottom()
        self.dragAction = dragAction
        self.kind = kind
    }
    
    //MARK: -
    private var transition: Edge
    private let top:Top
    private let bottom:Bottom
    private var dragAction:() -> ()
        
    //MARK: -
    private var portrait:Bool {
        verticalSizeClass == .regular
    }
    
    private var layout:AnyLayout {
        portrait ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
    }
}

extension AdaptableOverlay {
    enum Kind {
        case palette
        case counters
        case durationPicker
        case control
    }
}

struct HintLabel: View {
    @AppStorage(.Key.showHint) private var showHint = true
    let content:HintLabel.Content
    
    var body: some View {
        if showHint {
            VStack {
                Button {
                    withAnimation { Help.shared.show = true }
                } label: {
                    Label(content.title, systemImage: "chevron.compact.down")
                        .labelStyle(TitleSymbol())
                        .font(.system(size: 22))
                        .frame(maxWidth: .infinity)
                        .contentShape(.rect)
                }
                
                Divider()
            }
        }
    }
    
    init(content: HintLabel.Content = .dismiss) {
        self.content = content
    }
}

#Preview(body: {
    HintLabel(content: .dismiss)
})

extension HintLabel {
    struct Content {
        let title:String
        
        static let dismiss = HintLabel.Content(title: "Pull down to dismiss")
        static let save = HintLabel.Content(title: "Pull down to save")
        static let saveCheckmark = HintLabel.Content(title: "Save")
    }
}
