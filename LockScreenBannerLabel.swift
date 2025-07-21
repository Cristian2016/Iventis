//
//  File.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 25.06.2025.
//

import SwiftUI
import SwiftData
import MyPackage

struct LockScreenBannerLabel: View {
    let bubble:Bubble
    let bannerRank:Int
    
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.colorScheme) private var colorScheme
    
    @Environment(ViewModel.self) private var viewModel
    
    private var color:Color {
        colorScheme == .light ? .black : .white
    }
    
    var body: some View {
        Image.lockScreen
            .fontWeight(.bold)
            .foregroundStyle(bannerRank == bubble.rank ? color : .clear)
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
                UserFeedback.singleHaptic(.medium)
                
                guard bubbleHasBanner else {
                    viewModel.setBannerRank(.value(bubble.rank))
                    viewModel.secretary.confirmation(show: .lockScreen)
                    return
                }
                
                viewModel.secretary.bannerRankBubble(.show)
            }
    }
    
    private var bubbleHasBanner:Bool {
        Secretary.bannerRank == bubble.rank
    }
    
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }
}
