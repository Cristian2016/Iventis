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
    @AppStorage(.Key.showBottomHint) private var showBottomHint = true
    
    @UIApplicationDelegateAdaptor var appDelegate: IventisDelegate //2
    private let liveActivityManager = LiveActivityManager.shared
                    
    @Environment(\.scenePhase) private var phase
    
    private let viewModel = ViewModel.shared
    private let appStore = AppStoreLink.Store()

    func cleanup() {
        let context = viewModel.container.mainContext

        let objs = try? context.fetchCount(FetchDescriptor<StartDelay>())

        print("objects \(objs)")

        try? context.delete(model: StartDelay.self)
        try? context.save()
    }

    //MARK: -
    var body: some Scene {
        let secretary = viewModel.secretary
        
        WindowGroup {
            ViewHierarchy()
                .overlay {
                    SleepDisplayConfirmation(
                        secretary.showSleepAllowedConfirmation
                    )
                    CircleConfirmationLabel(secretary.circleConfirmationLabel)
                    CompactBubbleList(secretary.showBannerOverlay)
                    MoveOverlay(secretary.sessionMoveOverlay)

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
                .onChange(of: phase) {old, new in
                    if new == .background {
                        scheduleBannerKill()
                    }
                    
                    if new == .active {
                        shouldStartLiveActivity()
                    }
                    
                    handlePhaseChange(old, new) //1.2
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
                .task {
                    await viewModel.showLatestSessionMove()
                }
                .onOpenURL { url in
                    if url.absoluteString.contains("showMoreHelp") {
                        withAnimation {
                            viewModel.secretary.moreOverlay(.show)
                        }
                    }
                }
        }
        .modelContainer(viewModel.container)
        .backgroundTask(.appRefresh(.backgroundTask)) { _ in
            await LiveActivityManager.shared.killBanner()
        } //1
        .environment(viewModel)
        .environment(appStore)
    }
    
    //MARK: -
    //app refresh task
    private func scheduleBannerKill() { //1
        BGTaskScheduler.shared.cancelAllTaskRequests()
        
        let request = BGAppRefreshTaskRequest(identifier: .backgroundTask)
        request.earliestBeginDate = .now.addingTimeInterval(6 * 3600)

        UserDefaults.standard.set(
            request.earliestBeginDate, forKey: "scheduleBannerKillDate"
        )
        
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch let error {
            print("couldn't schedule background task \(error)")
        }
    }
    
    private var bannerKillDate:Date? {
        UserDefaults.standard.value(forKey: "scheduleBannerKillDate") as? Date
    }
    
    private var bannerKillTimes:Int {
        UserDefaults.standard.integer(forKey: .backgroundTask + "number")
    }
    
    private func increaseBannerKillTimes() async {
        let value = bannerKillTimes + 1
        UserDefaults.standard.set(value, forKey: .backgroundTask + "number")
    }

    private func shouldStartLiveActivity() {
        print("banner kill times \(bannerKillTimes)")
        liveActivityManager.startLiveActivity()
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
