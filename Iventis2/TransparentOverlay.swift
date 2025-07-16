//
//  TransparentOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 19.10.2024.
//

import SwiftUI

///Black.opacity(0.2)
struct TransparentOverlay: View {
    @Environment(ViewModel.self) private var viewModel
    @AppStorage(.Storage.useDarkPanelBackground) private var opaquePanelBG = false

    var body: some View {
        Color.black.opacity(0.15)
            .ignoresSafeArea() //4
            .onTapGesture {
                viewModel.secretary.userTappedBackground = true
                viewModel.secretary.stripOverlay()
            }
    }

    init?(_ show:Bool) {
        guard show else { return nil }
    }
}
