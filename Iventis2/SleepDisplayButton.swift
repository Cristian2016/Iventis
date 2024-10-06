//
//  DisplaySleepButton.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 22.10.2024.
//

import SwiftUI
import MyPackage

struct SleepDisplayButton: View {
    @Environment(ViewModel.self) private var viewModel
    
    var body: some View {
        let sleepAllowed = viewModel.secretary.sleepAllowed
        
        Button {
            toggleSleepAllowed()
        } label: {
            let title = sleepAllowed ? "Can Sleep" : "Cannot Sleep"
            let imageName = sleepAllowed ? "allowedToSleep" : "noSleep1"
            let primary = sleepAllowed ? Color.blue : .red
            
            Label(title, image: imageName)
                .symbolRenderingMode(.palette)
                .foregroundStyle(primary, .blue)
        }
    }
    
    // MARK: - methods
    private func toggleSleepAllowed() {
        UIApplication.shared.isIdleTimerDisabled.toggle()
        
        let sleepAllowed = UIApplication.shared.isIdleTimerDisabled
        viewModel.secretary.sleepAllowed = sleepAllowed ? false : true
    }
}

struct SleepDisplayLabel:View {
    @Environment(ViewModel.self) private var viewModel
    @State private var show = false
    
    var body: some View {
        ZStack {
            if show {
                ConfirmationLabel(content: content)
            }
        }
        .onChange(of: viewModel.secretary.sleepAllowed) {
            show = true
            
            delayExecution(.now() + 4.0) {
                withAnimation {
                    show = false
                }
            }
        }
    }
    
    private var content:ConfirmationLabel.Content {
        viewModel.secretary.sleepAllowed ? ConfirmationLabel.Content.autolockON : .autolockOff
    }
}

#Preview {
    SleepDisplayButton()
}
