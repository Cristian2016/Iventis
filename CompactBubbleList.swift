//
//  CompactBubbleList1.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 26.06.2025.
//

import SwiftUI
import SwiftData
import MyPackage

struct CompactBubbleList: View {
    @Query private var bubbles:[Bubble]
    
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    //MARK: -
    var body: some View {
        AdaptableOverlay1 {
            List {
                ForEach(bubbles) { bubble in
                    CircleButton(for: bubble)
                }
                .listRowBackground(Color.clear)
            }
            .safeAreaInset(edge: .top) {
                VStack {
                    Handle()
                    HeaderView(content: .bannerRankBubble)
                }
                .background(.overlay) //.thinMaterial
            }
            .listStyle(.plain)
            .frame(maxHeight: 350)
            .refreshable {
                viewModel.secretary.stripOverlay()
            }
        } bottom: {
            
        } dragAction: {
            viewModel.secretary.stripOverlay()
        }
        .padding(4)
    }
    
    //MARK: -
    private func CircleButton(for bubble:Bubble) -> some View {
        let color = Color(bubble.color.name)
        let isOnLockScreen = bubble.rank == Secretary.bannerRank
        
        return HStack {
            Circle()
                .fill(color)
                .frame(height: 60)
                .overlay {
                    if bubble.color == .siri {
                        Circle().strokeBorder(.tertiary)
                    }
                }
                .overlay {
                    if isOnLockScreen { checkmark }
                }
            
            Text(bubble.displayName)
                .padding(4)
                .background(.tertiary, in: .rect(cornerRadius: 4).stroke())
                .font(.title2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .interceptsGestures()
        .onTapGesture {
            guard !isOnLockScreen else { return }
            
            UserFeedback.singleHaptic(.medium)
            Task {
                viewModel.setBannerRank(.value(bubble.rank))
                viewModel.secretary.stripOverlay()
                viewModel.secretary.confirmation(show: .lockScreen)
            }
        }
    }
     
    //MARK: -
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }
    
    private var checkmark:some View {
        Image.checkmark
            .foregroundStyle(.white)
            .font(.overlayCheckmark)
            .fontWeight(.bold)
    }
    
    //MARK: -
    init?(_ show:Bool) {
        guard show else { return nil }
        
        let sort = SortDescriptor(\Bubble.rank, order: .reverse)
        _bubbles = Query(sort: [sort])
    }
}

//#Preview {
//    CompactBubbleList1()
//        .environment(ViewModel.shared)
//}
