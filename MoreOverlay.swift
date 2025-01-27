//
//  HelpOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 02.06.2025.
//


import Foundation
import UIKit
import Observation
import SwiftUI
import AppIntents
import MyPackage

struct MoreOverlay:View {
    @Environment(ViewModel.self) private var viewModel
    
    @AppStorage(.Key.showBottomHint) private var showHints = true
    @AppStorage(.Storage.showPlusButton) private var showPlusButton = true
    @AppStorage(.Storage.showLapTimes) private var showLapTimes = true
    @AppStorage(.Storage.showActiveSessionLabel) var showActiveSessionLabel = true
    @AppStorage(.Storage.useDarkPanels) private var useDarkPanels = false
    
    var body: some View {
        OverlayContainer(transition: .top) {
            Form {
                Section {
                    Toggle(isOn: $showHints) {
                        Text("Show Hints").font(.title3)
                        Text("At the bottom of the screen.")
                    }
                }
                
                Section {
                    VStack(alignment: .leading) {
                        Text("\(Image.lockScreen) Lock screen")
                        Text("Counter shows on device's lock screen")
                            .foregroundStyle(.secondary)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("\(Image.active) Active session")
                        Text("Counter has an active session")
                            .foregroundStyle(.secondary)
                    }
                    
                    Text("\(Image.xmark) Delete action")
                    Text("\(Image.reset) Reset action")
                    
                    Text("\(Image.displayAlwaysON) Display will not sleep automatically.")
                } header: {
                    Text("Symbol Meaning")
                }
                
                Section {
                    Toggle(isOn: $showActiveSessionLabel) {
                        Label("Active Session Label", image: "active")
                        Text("Displayed next to the counter.")
                    }
                    
                    Toggle(isOn: $showLapTimes) {
                        Label("Lap Start-Pause Times", systemImage: "clock")
                    }
                    
                    Toggle(isOn: $showPlusButton) {
                        Label("Plus Button", systemImage: "plus")
                        Text("Swipe right from left screen edge instead.")
                    }
                    
                    Toggle(isOn: $useDarkPanels) {
                        Label("Use Dark Panels", systemImage: "inset.filled.tophalf.rectangle.portrait")
                    }
                    
                } header: {
                    Text("Appearance")
                }
                
                Section {
                    textMe
//                    watchTutorial
                    settings
                }
                
                Section {
                    Button("Delete All Counters", role: .destructive) {
                        viewModel.removeAllData()
                    }
                    
                    VStack(alignment: .leading) {
                        Button("Delete All Recents", role: .destructive) {
                            viewModel.removeAllRecentDurations()
                        }
                        
                        Text("Recently used timer durations.")
                    }
                }
            }
        } dragAction: {
            viewModel.secretary.moreOverlay(.dismiss)
        }
        .onAppear {
            withAnimation(.default.delay(0.5)) {
                More.shared.showButton = false
            }
        }
    }
    
    //MARK: -
    @ViewBuilder
    private var textMe:some View {
        if let myemail = URL.myEmail {
            let image = Image(systemName: "envelope")
            Link("\(image) Text Me", destination: myemail)
        }
    }
    
    @ViewBuilder
    private var watchTutorial:some View {
        if let tutorial = URL.watchTutorial {
            let image = Image(systemName: "globe")
            Link("\(image) Watch Tutorial", destination: tutorial)
        }
    }
    
    @ViewBuilder
    private var settings:some View {
        if let settings = URL(string: UIApplication.openSettingsURLString) {
            let image = Image(systemName: "gear")
            Link("\(image) Settings", destination: settings)
        }
    }
    
    init?(_ show:Bool) {
        guard show else { return nil }
    }
}
