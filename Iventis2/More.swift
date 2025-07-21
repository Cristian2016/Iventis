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
                More.shared.show = true
            }
        }
    }
}

@Observable
final class More {
    var show = false
    var showButton = false

    var presentationDetent = PresentationDetent.height(80)

    private init() {}
    
    @MainActor static let shared = More()
}


extension More {
    struct MoreButton:View {
        private let timer = Timer.TimerPublisher(interval: 4.0, runLoop: .main, mode: .common).autoconnect()
        
        @Environment(ViewModel.self) private var viewModel
        @AppStorage(.Key.showInfo) private var showInfo = true

        var body: some View {
            AutoDismissView {
                HStack {
                    Button {
                        More.shared.presentationDetent = .fraction(1.0)
                    } label: {
                        Label("Settings", systemImage: "gear")
                    }

                    Divider()

                    Toggle(isOn: $showInfo) {
                        Text("Show Info")
                    }
                }
                .font(.title2)
                .padding(.horizontal)
            } dismissAction: {
                More.shared.show = false
            }
        }
    }
}

#Preview {
    MoreSheet(true)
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

        return "Swipe \(value) left edge. [Shake device](ez://showMoreHelp) for more."
        //[Shake device](ez://showMoreHelp) for more.
    }

    init?(show:Bool) {
        guard show else { return nil }
//        print("empty list init")
    }
}
