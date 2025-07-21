//
//  VideoPlayerView.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 11.08.2025.
//

import SwiftUI
import AVKit

struct VideoPlayerView: View {
    @State private var player:AVPlayer?

    var body: some View {
        if let player {
            VideoPlayer(player: player)
                .onAppear {
                    player.play()
                }
                .onLongPressGesture {
                    player.play()
                }
        }
    }

    init() {
        if let resource =
            Bundle.main.url(forResource: "cal.event", withExtension: "mov") {
            _player = State(initialValue: AVPlayer(url: resource))
        }
    }
}

#Preview {
    VideoPlayerView()
}
