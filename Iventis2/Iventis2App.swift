//
//  Iventis2App.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//1 signalTimer. without 1.1, signal will not be posted
//2 register a delegate so that local notifications show up when app active


import SwiftUI
import SwiftData
import Combine
import AppIntents

@main
struct Iventis2App: App {
    @UIApplicationDelegateAdaptor var appDelegate: IventisDelegate //2
    
    @Environment(\.scenePhase) private var phase
    private let viewModel = ViewModel.shared
    
    var body: some Scene {
        let secretary = viewModel.secretary
        
        WindowGroup {
            ViewHierarchy()
                .overlay {
                    TransparentOverlay()
                    
                    if let bubble = secretary.controlBubble {
                        ControlOverlay(bubble: bubble)
                    }
                    
                    if let bubble = secretary.moreOptionsBubble {
                        MoreOptionsOverlay(bubble: bubble)
                    }
                }
                .overlay {
                    if secretary.paletteShows {
                        PaletteOverlay()
                    }
                }
                .overlay { DurationPickerOverlay(secretary.manager) }
                .overlay {
                    if Help.shared.show {
                        HelpOverlay()
                    }
                }
                .overlay { SleepDisplayLabel() }
                .overlay {
                    if let actionKind = secretary.actionsOverlay {
                        MenuOverlay(actionKind: actionKind)
                    }
                }
                .environment(viewModel)
                .onChange(of: phase) {
                    print("phase \($0) to \($1)")
                    handle($0, $1) //1.2
                }
                .onAppear {
                    viewModel.signalTimer(.start) //1.1
                }
        }
        .modelContainer(viewModel.container)
    }
    
    private func handle(_ oldPhase:ScenePhase, _ newPhase:ScenePhase) {
        let entersBackground = oldPhase == .inactive && newPhase == .background
        let entersActive = newPhase == .active
        
        if entersBackground { viewModel.signalTimer(.pause) } //2a
        if entersActive { viewModel.signalTimer(.start) } //3a
        
        if newPhase == .inactive && oldPhase == .active {
            //viewModel.refreshWidgets()
        }
    }
    
    //MARK: -
    init() {
        UIRefreshControl.appearance().tintColor = .clear //hide spinner
    }
}
 
class IventisDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
     func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }
    
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        
        return .init([.banner, .sound])
    }
}
