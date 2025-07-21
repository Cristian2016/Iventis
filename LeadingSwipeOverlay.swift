//
//  LeadingSwipeOverlay.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 18.09.2025.
//

import SwiftUI
import MyPackage

struct LeadingSwipeOverlay: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(ViewModel.self) private var viewModel
    private var bubble:Bubble

    private var bubbleHasBanner:Bool {
        Secretary.bannerRank == bubble.rank
    }

    var body: some View {
        let isFavorite = bubble.favoriteDate != nil
        let bubbleHasBanner = self.bubbleHasBanner
        let tint = Color(bubble.color.name)

        AdaptableOverlay {
            HStack {
                Button {
                    UserFeedback.singleHaptic(.medium)

                    //⚠️ fuck this shit
                    delayExecution(.now() + 0.5) {
                        bubble.favoriteDate = !isFavorite ? .now : nil
                        viewModel.secretary.leadingSwipeBubble = nil
                    }

                } label: {
                    let title = !isFavorite ? "Favorite" : "Unfav"
                    let image = !isFavorite ? "star" : "star.slash"

                    Label(title, systemImage: image)
                        .labelStyle(VStyle())
                        .padding(10)
                }

                Button {
                    UserFeedback.singleHaptic(.medium)

                    guard bubbleHasBanner else {
                        viewModel.setBannerRank(.value(bubble.rank))
                        viewModel.secretary.confirmation(show: .lockScreen)
                        viewModel.secretary.leadingSwipeBubble = nil

                        return
                    }

                    viewModel.secretary.bannerRankBubble(.show)

                    viewModel.secretary.leadingSwipeBubble = nil
                } label: {
                    let title = bubbleHasBanner ? "Edit Lock Screen" : "Show on Lock Screen"

                    Label(title, image: "lockScreen")
                        .labelStyle(VStyle())
                        .padding(10)
                }
            }
            .buttonStyle(.glassProminent)
            .font(.title)
            .fontWeight(.medium)
            .tint(tint)
        } bottom: {

        } dragAction: {
            viewModel.secretary.leadingSwipeBubble = nil
        }
    }

    init?(_ bubble:Bubble?) {
        guard let bubble else { return nil }
        self.bubble = bubble
    }
}

//#Preview {
//    LeadingSwipeOverlay()
//}
