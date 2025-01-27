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
    @State private var selectedBubble:Bubble?
    @Query private var bubbles:[Bubble]
    
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    var body: some View {
        AdaptableOverlay1 {
            VStack {
                Handle()
                
                HeaderView(content: .bannerRankBubble)
                
                ScrollView {
                    LazyVGrid(columns: columns) {
                        ForEach(bubbles) { bubble in
                            CircleButton(for: bubble)
                        }
                    }
                }
                .frame(height: 250)
                .refreshable {
                    viewModel.secretary.stripOverlay()
                }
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
        
        return Button {
            UserFeedback.singleHaptic(.medium)
            Task {
                viewModel.setBannerRank(.value(bubble.rank))
                viewModel.secretary.stripOverlay()
                viewModel.secretary.confirmation(show: .lockScreen)
            }
        } label: {
            VStack {
                Circle()
                    .fill(color)
                    .overlay {
                        if bubble.color == .siri {
                            Circle().strokeBorder(.tertiary)
                        }
                    }
                    .overlay {
                        if bubble.rank == Secretary.bannerRank {
                            checkmark
                        }
                    }
                
                Text(bubble.displayName)
                    .padding(4)
                    .background {
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(.tertiary)
                    }
                    .font(.title2)
            }
        }
        .tint(.primary)
    }
    
    private var columns:[GridItem] {
        Array(repeating: GridItem(), count: isPortrait ? 4 : 6)
    }
    
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }
    
    private var checkmark:some View {
        Image.checkmark
            .foregroundStyle(.white)
            .font(.overlayCheckmark)
            .fontWeight(.bold)
    }
    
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
