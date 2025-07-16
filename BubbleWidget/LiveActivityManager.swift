//
//  LAModel.swift
//  Eventify
//
//  Created by Cristian Lapusan on 13.02.2024.
//

import ActivityKit
import Foundation
import Observation
import MyPackage
import SwiftData

/* Iventis.App
 -> startLiveActivity
 -> refresh(.appLaunch)
 */

//stale date: date when the system considers the Live Activity to be out of date.

@MainActor
@Observable class LiveActivityManager {
    var activity:BannerActivity?

    func startLiveActivity() {
        //make sure user allows it and bubbleRank is set
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        guard BannerActivity.activities.isEmpty else { return }

        let bannerBubble = UserDefaults.shared.value(forKey: "bannerRank") as? Int
        guard let bubble = bubble(for: bannerBubble) else {
            return
        }

        //set activity
        let attributes = BannerAttributes()

        //only if bubble.isRunning
        let state = bannerState(for: bubble)
        let content = BannerContent(state: state, staleDate: nil)

        //do not allow two activities
        if BannerActivity.activities.isEmpty {
            activity = try? BannerActivity.request(
                attributes: attributes,
                content: content,
                pushType: .none
            )
        }
    }

    ///refresh no matter the moment, just to keep banner responsive
    func refresh(for bubble:Bubble?) {
        guard
            let bubble,
            let rank = Secretary.bannerRank,
            bubble.rank == rank  else { return }

        let state = bannerState(for: bubble)
        let content = BannerContent(state: state, staleDate: nil)

        Task {
            await self.activity?.update(content)
        }
    }

    func refresh(_ moment:BannerMoment, for bubble:Bubble?) {
        guard
            let bubble,
            let rank = Secretary.bannerRank,
            bubble.rank == rank  else { return }
        
        switch moment {
            case .startDelay:
                let state = bannerState(for: bubble) //dynamic
                let content = BannerContent(state: state, staleDate: nil)
                
                Task {
                    await self.activity?.update(content)
                }
                
            case .start, .bannerRankChanged:
                self.startBanner(bubble)
                
            case .pause, .change:
                self.pauseBanner(bubble)
                
            case .reset:
                let state = BannerState(color: bubble.color.name,
                                        name: bubble.note,
                                        initialClock: bubble.initialClock,
                                        currentClock: bubble.initialClock,
                                        isTimer: bubble.isTimer,
                                        isTimerDone: false,
                                        estimatedEnd: nil,
                                        delay: 0.0,
                                        isRunning: false,
                                        sessionClosed: true,
                                        interval: bubble.isTimer ? bubble.initialClock : 0.0
                )
                let content = BannerContent(state: state, staleDate: nil)
                
                Task {
                    await self.activity?.update(content)
                }
                
            case .closeSession:
                let state = bannerState(for: bubble) //dynamic
                let content = BannerContent(state: state, staleDate: nil)
                
                Task {
                    await self.activity?.update(content)
                }
                
            case .colorChange:
                let state = bannerState(for: bubble)
                let content = BannerContent(state: state, staleDate: nil)
                
                Task {
                    await self.activity?.update(content)
                }
                
            case .killTimer:
                let state = bannerState(for: bubble)
                let content = BannerContent(state: state, staleDate: nil)
                
                Task {
                    await self.activity?.update(content)
                }
        }
    }
    
    private var isEnded:Bool {
        //visible, but a person, app, or system ended it, and it won’t update its content anymore
        BannerActivity.activities.first?.activityState == .ended
    }
        
    private func replaceEndedActivity() async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        
        let bannerRank = UserDefaults.shared.value(forKey: "bannerRank") as? Int
        guard let bubble = bubble(for: bannerRank) else { return }
        
        //remove ended activity
        let endedActivity = BannerActivity.activities.first
//        remove(activity: endedActivity)
       
        //set activity
//        _ = BannerAttributes()
        
        //only if bubble.isRunning
        let state = bannerState(for: bubble)
        let content = BannerContent(state: state, staleDate: nil)
        
        await endedActivity?.update(content)
        
        activity = endedActivity
    }
    
    private func setup() {
        //ended activity must be replaced, else use it
        let activities = BannerActivity.activities
                
        guard activities.count == 1 else { return }
        
        if isEnded {
            Task {
                await replaceEndedActivity()
            }
        } else {
            activity = BannerActivity.activities.first
        }
    }
    
    let center = NotificationCenter.default
    
    var task:Task<(),Never>?
    
    //ViewModel notifies bannerRank changes
    private func observeBannerRank() {
        guard task == nil else { return }
        
        task = Task {
            let notifications = center.notifications(named: .bannerRankChanged)
            
            for await notification in notifications {
                if notification.name == .bannerRankChanged {
                    Task { @MainActor in
                        guard let rank = Secretary.bannerRank else { return }
                        guard let bubble = self.bubble(for: Int(rank)) else { return }
                        
                        self.refresh(.bannerRankChanged, for: bubble)
                    }
                }
            }
        }
    }
    
    func bubble(for rank:Int?) -> Bubble? {
        guard let rank else { return nil }
        
        let predicate = #Predicate<Bubble>{ $0.rank == rank }
        let fetchDescriptor = FetchDescriptor(predicate: predicate)
        
        return try? ViewModel.shared.container.mainContext.fetch(fetchDescriptor).first
    }
    
    //MARK: -
    static let shared = LiveActivityManager()
    
    private init() {
        setup()
        observeBannerRank()
    }
}

extension LiveActivityManager {
    private func bannerState(for bubble:Bubble) -> BannerState {
        BannerState(color: bubble.color.name,
                    name: bubble.note,
                    initialClock: bubble.initialClock,
                    currentClock: bubble.currentClock,
                    isTimer: bubble.isTimer,
                    isTimerDone: bubble.state == .timerIsDone,
                    estimatedEnd: bubble.startDelay?.estimatedEnd,
                    delay: bubble.startDelay?.initialClock,
                    isRunning: bubble.isRunning,
                    sessionClosed: bubble.latestSession?.isClosed ?? false,
                    interval: self.timeInterval(for: bubble)
        )
    }
    
    enum BannerMoment {
        case change
        case start
        case pause
        case closeSession
        case colorChange
        case reset
        case bannerRankChanged
        case killTimer
        case startDelay
    }
    
    private func startBanner(_ bubble:Bubble) {
        let attributes = BannerAttributes()
        let state = bannerState(for: bubble)
        
        Task {
            let content = ActivityContent(state: state, staleDate: nil)
            
            if BannerActivity.activities.isEmpty {
                self.activity = try? Activity.request(attributes: attributes,
                                                      content: content,
                                                      pushType: .none)
            } else {
                await activity?.update(content)
            }
        }
    }
    
    private func pauseBanner(_ bubble:Bubble) {
        let interval = TimeInterval(bubble.currentClock)
        
        let latestSessionClosed = bubble.latestSession?.isClosed ?? false
                
        let state = BannerState(color: bubble.color.name,
                                name: bubble.note,
                                initialClock: bubble.initialClock,
                                currentClock: bubble.currentClock,
                                isTimer: bubble.isTimer,
                                isTimerDone: bubble.state == .timerIsDone,
                                estimatedEnd: bubble.startDelay?.estimatedEnd,
                                isRunning: false,
                                sessionClosed: latestSessionClosed,
                                interval: interval
        )
        
        Task {
            let content = BannerContent(state: state, staleDate: nil)
            
            if BannerActivity.activities.isEmpty {
                let attributes = BannerAttributes()
                self.activity = try? Activity.request(attributes: attributes,
                                                      content: content,
                                                      pushType: .none)
            } else {
                await self.activity?.update(content)
            }
        }
    }
    
    //dismiss live activity
    func killBanner() async {
        await self.activity?.end(nil, dismissalPolicy: .immediate)
        self.activity = nil //⚠️ 1
    }
    
    //where to start counting or where to pause
    private func timeInterval(for bubble:Bubble) -> TimeInterval {
        let currentClock = bubble.currentClock
        
        guard bubble.isRunning else { return currentClock }
        
        let elapsedSinceLastStart = bubble.elapsedSinceLastStart
        
        //timer remaining for running bubble, stopwatch progress for running stopwatch
        let delta = bubble.isTimer ?
        currentClock - elapsedSinceLastStart : currentClock + elapsedSinceLastStart
        
        return TimeInterval(bubble.isTimer ? delta : -delta)
    }
}
