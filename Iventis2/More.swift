//
//  Help.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 04.11.2024.
//

import Foundation
import UIKit
import Observation
import SwiftUI
import AppIntents
import MyPackage

extension UIView {
    open override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        super.motionEnded(motion, with: event)
        if motion == .motionShake {
            if !More.shared.show {
                withAnimation {
                    More.shared.showButton = true
                }
            }
        }
    }
}

@Observable
final class More {
    var show = false
    var showButton = false
    
    private init() {}
    
    @MainActor static let shared = More()
}


extension More {
    struct MoreButton:View {
        private let timer = Timer.TimerPublisher(interval: 4.0, runLoop: .main, mode: .common).autoconnect()
        
        @Environment(ViewModel.self) private var viewModel
        
        var body: some View {
            AutoDismissView {
                Button {
                    withAnimation {
                        viewModel.secretary.moreOverlay(.show)
                    }
                } label: {
                    Label("More", systemImage: "inset.filled.tophalf.bottomhalf.rectangle")
                        .font(.system(size: 50, weight: .medium))
                        .labelStyle(VStyle())
                }
                .padding()
                .background(.regularMaterial, in: .rect(cornerRadius: 14))
                .padding(.leading)
                .transition(.asymmetric(insertion: .slide, removal: .move(edge: .leading)))
            } dismissAction: {
                More.shared.showButton = false
            }
            .environment(\.colorScheme, .dark)
            .tint(.white)
        }
        
        init?(_ show:Bool) {
            guard show else { return nil }
        }
    }
}

#Preview {
    MoreOverlay(true)
}

struct EmptyList:View {
    @Environment(ViewModel.self) private var viewModel
    
    var body: some View {
        ContentUnavailableView {
            Text("No Counter")
                .myFont(.title, lineLimit: nil)
                .fontWeight(.bold)
            Text(text)
                .myFont(.body, lineLimit: nil)
                .foregroundStyle(.secondary)
        }
    }

    private var text:LocalizedStringKey {
        let isIPad = UIDevice.isIPad
        let value = isIPad ? "along" : "from"

        return "Swipe \(value) left edge, or tap plus button. [Shake device](ez://showMoreHelp) for more."
    }

    init?(show:Bool) {
        guard show else { return nil }
//        print("empty list init")
    }
}
