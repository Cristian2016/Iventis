//
//  Iventis2App.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//1 signalTimer. without 1.1, signal will not be posted
//2 register a delegate so that local notifications show up when app active
//UNUserNotificationCenterDelegate: set IventisDelegate as the delegate for UNUserNotificationCenter
//3 the SwifUI version of register BGTaskScheduler.shared.register. Do not use the older API to register task
//4 //e -l objc -- (void)[[BGTaskScheduler sharedScheduler] _simulateLaunchForTaskWithIdentifier:@"com.Me.Iventis2.appRefresh1"]
//https://stackoverflow.com/questions/77494254/background-task-backgroundtask-doesnt-work-in-swiftui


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
    @UIApplicationDelegateAdaptor var appDelegate: IventisDelegate //2
    private let liveActivityManager = LiveActivityManager.shared

    @AppStorage(.Key.showInfo) private var showInfo = true

    @Environment(\.scenePhase) private var phase
    
    private let viewModel = ViewModel.shared
    private let appStore = AppStoreLink.Store()

    //MARK: -
    var body: some Scene {
        let secretary = viewModel.secretary
        
        WindowGroup {
            ZStack {
                ViewHierarchy()
                    .overlay {
                        SleepDisplayConfirmation(
                            secretary.showSleepAllowedConfirmation
                        )
                        CircleConfirmationLabel(secretary.circleConfirmationLabel)
                        CompactBubbleList(secretary.showBannerOverlay)
                        MoveOverlay(secretary.sessionMoveOverlay)
                    }
                    .overlay(alignment: .bottom) {
                        if secretary.path.isEmpty {
                            AddNoteButton(lap: viewModel.secretary.addNoteButton)
                        }
                    }
                    .task {
                        await viewModel.showLatestSessionMove()
                    }
                    .onAppear {
                        viewModel.signalTimer(.start) //1.1
                        liveActivityManager.startLiveActivity()
                    }
                    .onDisappear {
                        //removong observers??? I forgot :)))
                        viewModel.secretary.task?.cancel()
                        viewModel.task?.cancel()
                        liveActivityManager.task?.cancel()
                    }
                    .onChange(of: phase) {
                        let appVisible = $1 == .active

                        if appVisible {
                            liveActivityManager.startLiveActivity()
                        }

                        handlePhaseChange($0, $1) //1.2
                    }
                    .onOpenURL { url in
                        if url.absoluteString.contains("showMoreHelp") {
                            withAnimation {
                                viewModel.secretary.moreOverlay(.show)
                            }
                        }
                    }
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)

                if showInfo {
                    BottomHintOverlay()
                }
            }
        }
        .modelContainer(viewModel.container)
        .backgroundTask(.appRefresh(.backgroundTask)) { _ in
            await LiveActivityManager.shared.killBanner()
            await BGManager.shared.saveKillDate()
            await BGManager.shared.scheduleBannerKill()
        } //1
        .environment(viewModel)
        .environment(appStore)
    }
    
    //MARK: -
    private var bannerKillDate:Date? {
        UserDefaults.standard.value(forKey: "scheduleBannerKillDate") as? Date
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
    //Code=3 "(null)" UserInfo={Unrecognized Identifier} if id not in the info.plist
    static let backgroundTask = "com.Me.Iventis2.appRefresh1"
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


struct DeletableView:View {
    var body: some View {
        VStack {
            if let latestScheduledKillDate {
                Text("Scheduled \(latestScheduledKillDate.hms)")
            }

            if let latestKillDate {
                Text("Killed \(latestKillDate.hms)")
            }
        }
        .padding()
        .background(.regularMaterial, in: .rect(cornerRadius: 14))
    }

    private var latestScheduledKillDate:Date? {
        UserDefaults.standard.value(forKey: "scheduledKillDates") as? Date
    }

    private var latestKillDate:Date? {
        UserDefaults.standard.value(forKey: "killDates") as? Date
    }
}
