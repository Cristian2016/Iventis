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

extension UIView {
    open override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        super.motionEnded(motion, with: event)
        if motion == .motionShake {
            if !Help.shared.show {
                withAnimation {
                    Help.shared.show = true
                }
                print("show help")
            }
        }
    }
}

@Observable
final class Help {
    var show = false
    
    private init() {}
    
    @MainActor static let shared = Help()
}
struct HelpOverlay:View {
    @Environment(ViewModel.self) private var viewModel
    
    @AppStorage(.Key.showPlusButton) private var showPlusButton = true
    
    @AppStorage(.Key.showHint) private var showHint = true
    
    @AppStorage(.Key.bigHeaders) private var bigHeaders = true
    
    var body: some View {
        OverlayContainer(transition: .top) {
            Form {
//                Section("Appearance") {
//                    Toggle(isOn: $showPlusButton) {
//                        Text("Show Plus Button")
//                        Text("Right swipe from left edge instead.")
//                    }
//                }
                
                SiriTipView(intent: StartCounter())
                
                Section {
                    Link("Watch Tutorial", destination: URL(string: "https://apple.com")!)
                }
                
                Section {
                    Button("Delete All Counters", role: .destructive) {
                        viewModel.removeAllData()
                    }
                    
                    VStack(alignment: .leading) {
                        Button("Delete All Recents", role: .destructive) {
                            viewModel.removeAllRecentDurations()
                        }
                        
                        Text("Deletes all recently used timer durations.")
                    }
                }
            }
        } dragAction: {
            Help.shared.show = false
        }
    }
}

#Preview {
    HelpOverlay()
}

struct EmptyList:View {
    @AppStorage(.Key.showPlusButton) private var showPlus = true
    
    var body: some View {
        ContentUnavailableView {
            Text("No Counter")
                .font(.title2)
                .fontWeight(.bold)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
    
    private var text:LocalizedStringKey {
        if showPlus {
            "Swipe right from left edge, or tap plus button. Shake device for help, or [watch tutorial](https://www.apple.com)."
        } else {
            "Swipe right from left edge. Shake device for help, or [watch tutorial](https://www.apple.com)."
        }
    }
}
