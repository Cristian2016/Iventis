//
//  Iventis2App.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//1 signalTimer. without 1.1, signal will not be posted
//2 register a delegate so that local notifications show up when app active
//UNUserNotificationCenterDelegate: set IventisDelegate as the delegate for UNUserNotificationCenter


import SwiftUI
import SwiftData
import Combine
import AppIntents
import ActivityKit
import MyPackage
import BackgroundTasks

import BackgroundTasks

typealias BannerActivity = Activity<BannerAttributes>
typealias BannerContent = ActivityContent<BannerActivity.ContentState>
typealias BannerState = BannerAttributes.ContentState

@main
struct Iventis2App: App {
    @AppStorage(.Key.showBottomHint) private var showBottomHint = true
    
    @UIApplicationDelegateAdaptor var appDelegate: IventisDelegate //2
    private let liveActivityManager = LiveActivityManager.shared
                    
    @Environment(\.scenePhase) private var phase
    private let viewModel = ViewModel.shared
    
    var body: some Scene {
        let secretary = viewModel.secretary
        
        WindowGroup {
            ViewHierarchy()
                .overlay {
                    SleepDisplayConfirmation(secretary.showSleepAllowedConfirmation)
                    CircleConfirmationLabel(secretary.circleConfirmationLabel)
                    CompactBubbleList(secretary.showBannerOverlay)
                    SessionMoveOverlay(secretary.sessionMoveOverlay)

                    MoreOverlay(More.shared.show)
                    ConfirmationActionLabel(secretary.confirmationActionLabel)
                }
                .overlay(alignment: .topLeading) {
                    More.MoreButton(More.shared.showButton)
                }
                .overlay(alignment: .bottom) {
                    if showBottomHint {
                        BottomHintOverlay()
                    }
                    
                    if secretary.path.isEmpty {
                        AddNoteButton(lap: viewModel.secretary.addNoteButton)
                    }
                }
                .onChange(of: phase) {
                    handlePhaseChange($0, $1) //1.2
                }
                .task {
                    await viewModel.showLatestSessionMove()
                }
                .onAppear {
                    viewModel.signalTimer(.start) //1.1
                    liveActivityManager.startLiveActivity()
                }
                .onDisappear {
                    viewModel.secretary.task?.cancel()
                    viewModel.task?.cancel()
                    liveActivityManager.task?.cancel()
                }
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .environment(viewModel)
                .onOpenURL { url in
                    if url.absoluteString.contains("showMoreHelp") {
                        withAnimation {
                            viewModel.secretary.moreOverlay(.show)
                        }
                    }
                }
        }
        .modelContainer(viewModel.container)
//        .backgroundTask(.appRefresh(.backgroundTask)) { value in
//            print("backgroundTask executed")
//            Task {
//               await LiveActivityManager.shared.killBanner()
//            }
//        }
    }
    
    //MARK: -
    //app refresh task
    private func submitBackgroundTask() {
        let task = BGAppRefreshTaskRequest(identifier: .backgroundTask)
        task.earliestBeginDate = .now.addingTimeInterval(60)
        
        do {
            try BGTaskScheduler.shared.submit(task)
            print("background task submitted")
        } catch let error {
            print("couldn't schedule background task \(error)")
        }
    }
    
    private func handleBackgroundTask() async {
        UserDefaults.standard.set("pula mea de ce???", forKey: .backgroundTask)
    }
        
    private var height:CGFloat {
        let wScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        let topInset = wScene?.windows.first?.safeAreaInsets.top
        return max(50, topInset ?? 50)
    }
    
    private func handlePhaseChange(_ oldPhase:ScenePhase, _ newPhase:ScenePhase) {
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

extension String {
    ///for background mode app refresh task
    static let backgroundTask = "com.Me.Iventis2.appRefresh"
}

class IventisDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    
    typealias ClosureType = (UNNotificationPresentationOptions) -> Void
    
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        //background tasks
        //register handler for tasks
        //submit task to be scheduled
        //handle task when it runs
        
        UNUserNotificationCenter.current().delegate = self
        return true
    }
    
    //⚠️ async version crashes! why???
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping ClosureType) {
            //list: show in the notificationCenter
            //badge, banner, list, sound
            completionHandler([.sound, .banner, .list])
        }
    
    //executes when the user performs a notification action
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void) {
            
        }
    
    //MARK: - Background Modes
}
