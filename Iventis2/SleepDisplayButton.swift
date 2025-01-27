//
//  DisplaySleepButton.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 22.10.2024.
//

import SwiftUI
import MyPackage

struct InfoButton:View {
    @Environment(\.verticalSizeClass) private var sizeClass
    @Environment(ViewModel.self) private var viewModel
    
    var body: some View {
        let show = viewModel.secretary.showDetailViewTips
        
        if sizeClass == .regular {
            Button {
                viewModel.secretary.showDetailViewTips.toggle()
            } label: {
                let image = show ? "hideInfo" : "showInfo"
                Label("Tips", image: image)
            }
        }
    }
}

struct SleepDisplayButton: View {
    @Environment(ViewModel.self) private var viewModel
    
    var body: some View {
        let sleepAllowed = viewModel.secretary.sleepAllowed
        
        Button {
            toggleSleepAllowed()
        } label: {
            let title = sleepAllowed ? "Device allowed to sleep" : "Display Not Allowed to Sleep"
            let imageName = sleepAllowed ? "sun.horizon" : "sun.horizon.fill"
            
            Label(title, systemImage: imageName)
        }
    }
    
    // MARK: - methods
    private func toggleSleepAllowed() {
        UIApplication.shared.isIdleTimerDisabled.toggle()
        
        let sleepAllowed = UIApplication.shared.isIdleTimerDisabled
        viewModel.secretary.sleepAllowed = sleepAllowed ? false : true
    }
}

struct SleepDisplayButton1: View {
    @Environment(ViewModel.self) private var viewModel
    
    var body: some View {
        let sleepAllowed = viewModel.secretary.sleepAllowed
        
        Menu {
            //buttons
            Button {
                viewModel.secretary.bannerRankBubble(.show)
            } label: {
                Label("Lock Screen Counter", image: "lockScreen")
            }
        } label: {
            let title = sleepAllowed ? "Device allowed to sleep" : "Display Not Allowed to Sleep"
            let imageName = sleepAllowed ? "sun.horizon" : "sun.horizon.fill"
            
            Label(title, systemImage: imageName)
        } primaryAction: {
            toggleSleepAllowed()
        }
    }
    
    // MARK: - methods
    private func toggleSleepAllowed() {
        UIApplication.shared.isIdleTimerDisabled.toggle()
        
        let sleepAllowed = UIApplication.shared.isIdleTimerDisabled
        viewModel.secretary.sleepAllowed = sleepAllowed ? false : true
    }
}

struct SleepDisplayConfirmation:View {
    @Environment(ViewModel.self) private var viewModel
    @State private var show = false
    
    private let timer
    = Timer.TimerPublisher(interval: 4.0,
                           runLoop: .main,
                           mode: .default).autoconnect()
    
    var body: some View {
        if show {
            ConfirmationLabel(content: content)
                .onReceive(timer) { _ in
                    withAnimation {
                        viewModel.secretary.showSleepAllowedConfirmation = false
                    }
                }
        }
    }
    
    private var content:ConfirmationLabel.Content {
        viewModel.secretary.sleepAllowed ? ConfirmationLabel.Content.autolockON : .autolockOff
    }
    
    init?(_ show:Bool) {
        guard show else { return nil }
        _show = State(initialValue: true)
    }
}

#Preview {
    SleepDisplayButton()
}
