//
//  AdaptableOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 07.11.2024.
//

import SwiftUI

///ex: Confirm delete session, etc
struct ConfirmationOverlay<Content:View>:View {
    @Environment(ViewModel.self) private var viewModel
    
    var body: some View {
        ScrollView {
            VStack {
                Handle()
                content
            }
            .padding(10)
            .background { Overlay() }
        }
        .scrollClipDisabled()
        .scrollIndicators(.hidden)
        .refreshable { dragAction() }
        .padding(2)
    }
    
    //MARK: -
    init(@ViewBuilder top: () -> Content,
         dragAction: @escaping () -> ()) {
        
        self.content = top()
        self.dragAction = dragAction
    }
    
    //MARK: -
    private let content:Content
    private var dragAction:() -> ()
}
