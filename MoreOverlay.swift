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
    
    @AppStorage("appPurchaseDate") private var appDate:Date?
    
    @AppStorage(.Key.showBottomHint) private var showHints = true
    @AppStorage(.Storage.showPlusButton) private var showPlusButton = true
    @AppStorage(.Storage.showLapTimes) private var showLapTimes = true
    @AppStorage(.Storage.showActiveSessionLabel) var showActiveSessionLabel = true
    @AppStorage(.Storage.useDarkPanels) private var useDarkPanels = false
    
    var body: some View {
        OverlayContainer(transition: .top) {
            NavigationStack {
                Form {
                    Section {
                        Toggle(isOn: $showHints) {
                            Text("Show Hints").font(.title3)
                            Text("At the bottom of the screen.")
                        }

//                        Button {
//                            let activityManager = LiveActivityManager.shared
//                            Task {
//                                await activityManager.refreshLiveActivity()
//                            }
//                        } label: {
//                            Text("Live Activity")
//                        }
                    }

                    Section {
                        VStack(alignment: .leading) {
                            Text("\(Image.lockScreen) Lock screen banner")
                            Text("Shows on device's lock screen")
                                .foregroundStyle(.secondary)
                        }
                        
                        VStack(alignment: .leading) {
                            Text("\(Image.active) Active session")
                            Text("Counter has one active session")
                                .foregroundStyle(.secondary)
                        }
                        
                        Text("\(Image.xmark) Delete and \(Image.reset) Reset actions")

                        Text("\(Image.displayAlwaysON) Display Auto-Lock disabled")
                    } header: {
                        Text("Symbols")
                    }
                    
                    Section {
                        Toggle(isOn: $useDarkPanels) {
                            Label("Dark Panels", systemImage: "inset.filled.tophalf.rectangle.portrait")
                        }

                        Toggle(isOn: $showActiveSessionLabel) {
                            Label("Show Active Label", image: "active")
                            Text("Displayed next to the counter.")
                        }
                        
                        Toggle(isOn: $showLapTimes) {
                            Label("Show Lap Start-Pause", systemImage: "clock")
                        }
                        
                        Toggle(isOn: $showPlusButton) {
                            Label("Show Plus Button", systemImage: "plus")
                            Text("Or swipe from left screen edge.")
                        }
                        
                    } header: {
                        Text("Appearance")
                    }

                    Section {
                        ForEach(importantTitles, id: \.self) { pair in
                            NavigationLink(value: pair) {
                                Label(pair.title, systemImage: pair.image)
                            }
                        }
                    } header: {
                        Text("Important!")
                    }

                    Section {
                        textMe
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
                .navigationDestination(for: Pair.self) { pair in
                    if let text = focusModeText[pair.number] {
                        Text(text)
                            .frame(maxHeight: .infinity, alignment: .top)
                            .padding()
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
    
    private let focusModeText:[Int:LocalizedStringKey] = [0 : """
    **Make sure silent mode is turned OFF**\nThe alarm will not sound if your device is in [silent mode](https://support.apple.com/guide/iphone/silence-iphone-iph81c7fd7d1/ios). This is not a bug—it’s an Apple restriction.
    
    **Make sure FlexCount is allowed in Focus Mode**\nOpen Settings App > Focus > Do Not Disturb > Apps > Allow Notifications From > tap 'Add Apps' > select 'FlexCount' from the list.
    
    Apply for all focus modes, if you have more than one.  
    """,
                                                          
        1: "***Resetting or deleting a counter, deleting days or sessions, do not remove calendar events.***\nIf you use the app to save activities as calendar events, you can freely reset or delete counters, remove days or sessions, and so on. These actions won’t delete any events from the Calendar app. It’s a good idea to reset counters occasionally to keep things organized.",
                                                          
        2: "***Send events to a particular calendar automatically.***\nIf your counter has a note, and there’s a calendar in the Calendar app with the same name as that note, new events you save will automatically go into that calendar."
    ]
    
    private let importantTitles:[Pair] = [
        .init(number: 0, title: "Make sure alarm rings...", image: "bell.and.waves.left.and.right"),
        .init(number: 1, title: "Keep things tidy", image: "robotic.vacuum"),
        .init(number: 2, title: "Link counter to a particular calendar", image: "calendar.badge.clock")
    ]
    
    struct Pair:Hashable {
        let number:Int
        let title:String
        let image:String
    }
}

