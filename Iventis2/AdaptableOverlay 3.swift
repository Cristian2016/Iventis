//
//  AdaptableOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 07.11.2024.
//⚠️1 blocks gestures to propagate to scroll view

import SwiftUI

///has two parts" Top and Bottom, which, if view rotates, become left and right
struct SegmentedOverlay<Top:View, Bottom:View>:View {
    @AppStorage(.Storage.useDarkPanels) private var useDarkPanels = false
    
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(ViewModel.self) private var viewModel
    
    @Environment(\.colorScheme) private var colorScheme

    private let kind:Kind
    
    var body: some View {
        let portrait = self.portrait
        let width = portrait ? CGFloat(370) : .infinity

        ScrollView {
            layout {
                top
                    .padding(10)
                    .onTapGesture {}
                    .background(
                        .overlay, in: .rect(cornerRadius: .Overlay.cornerRadius)
                    )
                    .compositingGroup() //prevents shadow on every view
                    .standardShadow()
                bottom
                    .padding(10)
                    .onTapGesture {}
                    .background(
                        .overlay, in: .rect(cornerRadius: .Overlay.cornerRadius)
                    )
                    .compositingGroup() //prevents shadow on every view
                    .standardShadow()
                    .padding(.horizontal, extraPadding ? 10 : 0)
            }
            .containerRelativeFrame(.vertical) //3
         }
        .frame(maxHeight: 500)
        .scrollClipDisabled()
        .frame(maxWidth: width)
        .scrollIndicators(.hidden)
        .onTapGesture {
            dragAction()
        }
        .refreshable { dragAction() }
        .transition(.move(edge: transition))
        .ignoresSafeArea(edges: [.top, .bottom])
        .environment(\.colorScheme, useDarkPanels ? .dark : colorScheme)
    }
    
    //MARK: -
    private var transition: Edge
    private var extraPadding:Bool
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
    
    //MARK: -
    init(transition: Edge = .leading,
         _ kind:Kind = .palette,
         extraPadding:Bool = false,
         @ViewBuilder top: () -> Top,
         @ViewBuilder bottom: () -> Bottom,
         dragAction: @escaping () -> ()) {
        
        self.transition = transition
        self.extraPadding = extraPadding
        self.top = top()
        self.bottom = bottom()
        self.dragAction = dragAction
        self.kind = kind
    }
}

extension SegmentedOverlay {
    enum Kind {
        case palette
        case counters
        case durationPicker
        case control
    }
}
