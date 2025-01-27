//
//  File.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 25.06.2025.
//

import SwiftUI
import SwiftData
import MyPackage

struct BannerRankLabel: View {
    let bubble:Bubble
    let bannerRank:Int
    
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(ViewModel.self) private var viewModel
    
    var body: some View {
        if bannerRank == bubble.rank {
            Image.lockScreen
                .fontWeight(.bold)
                .font(isPortrait ? .subheadline : .largeTitle)
                .frame(width: 50, alignment: .topTrailing)
                .frame(maxHeight: .infinity, alignment: .topTrailing)
                .interceptsGestures()
                .onTapGesture {
                    //toggle DetailView
                    let showDetailView = viewModel.secretary.path.isEmpty
                    viewModel.secretary.path = showDetailView ? [bubble] : []
                }
                .onLongPressGesture {
                    //show overlay
                    UserFeedback.singleHaptic(.medium)
                    viewModel.secretary.bannerRankBubble(.show)
                }
        }
    }
    
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }
}
