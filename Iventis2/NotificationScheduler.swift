//
//  Coordinator.swift
//  Time Bubbles
//
//  Created by Cristian Lăpușan on Thu  25.02.2021.
//1 conform UNNotificationRequest to Sendable
//2 user pauses the timer, so scheduled notification will be removed
//3 ex: 10 minutes timer started. notification scheduled at 10 min after start
//4 user changes bubble.name, notification must be updated
//⚠️ Notifications do not show by default when app in foreground. Iventis needs an appdelegate and must implement method userNotificationCenter willPresent. Do not forget to set the notification center delegate to IventisDelegate class!

import Foundation
import UserNotifications
import UIKit
import CoreData
import SwiftUI
import MyPackage

extension  NotificationScheduler {
    typealias Action = UNNotificationAction
    typealias Content = UNMutableNotificationContent
    typealias Category = UNNotificationCategory
}

extension UNNotificationRequest : @unchecked @retroactive Sendable {  } //1

actor NotificationScheduler {
    // MARK: - Public
    func requestPermission() {
        let center = UNUserNotificationCenter.current()
        
        //check if user granted permission already
        
        center.requestAuthorization(options: options) {
            completed, error in
            
        }
    }
    
    @MainActor
    func convert(_ bubble:Bubble) -> BubbleMirror {
        //make an exception for timer.done with sd.running
        let currentClock = (bubble.startDelay != nil && bubble.state == .timerIsDone) ? bubble.initialClock : bubble.currentClock
        
        return BubbleMirror(
            bubble.rank,
            bubble.color,
            bubble.note,
            bubble.initialClock,
            currentClock,
            bubble.startDelay?.currentClock
        )
    }
    
    @MainActor
    func handleToggleStartDelay(for bubble:Bubble) async {
        guard bubble.isTimer else { return }
        
        if bubble.startDelay != nil {
            let mirror = convert(bubble)
            
            Task.detached {
                await self.setNotification(for: mirror)
            }
        } else {
            let rank = bubble.rank
            Task.detached {
                await self.cancel(for: rank)
            }
        }
    }
    
    @MainActor
    func handleToggleSD(_ bubble:Bubble) async {
        guard bubble.isTimer else { return }
        
        let isRunning = bubble.startDelay?.isRunning ?? false
        
        if bubble.state == .timerIsDone {
            let mirror = convert(bubble)
            
            Task.detached {
                await self.setNotification(for: mirror)
            }
            
            return
        }
        
        if isRunning {
            let mirror = convert(bubble)
            Task.detached {
                await self.setNotification(for: mirror)
            }
        } else {
            let rank = bubble.rank
            Task.detached {
                await self.cancel(for: rank)
            }
        }
    }
    
    @MainActor
    func handleToggle(_ bubble:Bubble) async {
        guard bubble.isTimer else { return }
        
        let isRunning = bubble.isRunning
        
        if isRunning {
            let mirror = convert(bubble)
            Task.detached {
                await self.setNotification(for: mirror)
            }
        } else {
            let rank = bubble.rank
            Task.detached {
                await self.cancel(for: rank)
            }
        }
    }
    
    //start notification
    func setNotification(for mirror:BubbleMirror) {
        guard mirror.currentClock > 0 else { return }
        
        let duration = mirror.initialClock
        
        let triggerTimeInterval =
        mirror.currentClock + (mirror.startDelayDuration ?? 0.0)
            
        //1.notification content
        let content = Content()
        
        let sound = UNNotificationSound(named: UNNotificationSoundName("magic.mp3"))
        content.sound = sound
        content.userInfo = ["duration": Int(duration),
                            "sticky":mirror.name ?? mirror.color.displayName,
                            "color":mirror.color.rawValue,
                            "timerIdentifier":mirror.rank,
                            "date":Date(),
                            "triggerTimeInterval":triggerTimeInterval]
        
        content.categoryIdentifier = CategoryName.zeroTimer /* ⚠️  */
        
        let name = mirror.name
        let color = mirror.color.displayName
        
        content.title = notificationTitle(name, color)
        content.body = "Duration \(duration.timerTitle)"
        
        if let image = image(for: mirror.color.name) {
            content.attachments = [image]
        }
        
        //2.trigger
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: triggerTimeInterval, repeats: false)
        
        //request with 1 and 2
        let request = UNNotificationRequest(identifier: String(mirror.rank), content: content, trigger: trigger)
        
        //category with actions
        let zeroTimerCategory = Category(identifier: CategoryName.zeroTimer,
                                         actions: [],
                                         intentIdentifiers: [], /* Siri */
                                         options: [])
        
        let center = UNUserNotificationCenter.current()
        
        center.setNotificationCategories([zeroTimerCategory])
        center.add(request)
    } //3
    
    //cancel notification delivery
    ///ex:user pauses timer
    func cancel(for rank:Int?) {
        guard let rank else { return }
        let ids = [String(rank)]
        
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ids)
    } //2
    
    func removePendingNotifications(for timer:Bubble) {
        
        guard timer.isTimer else { return }
        
        let id = String(timer.rank)
        
        let center = UNUserNotificationCenter.current()
        
        //remove 1.delivered and 2.'not yet delivered' notifications
        center.removeDeliveredNotifications(withIdentifiers: [id])
        center.removePendingNotificationRequests(withIdentifiers: [id])
    }
    
    func updateTitle(for timer:Bubble) async throws {
        guard
            timer.isTimer, timer.state == .running else { return }
        
        let momentOfStickyNoteSet = Date()
        
        let center = UNUserNotificationCenter.current()
        let requests = await center.pendingNotificationRequests() //⚠️1
        
        guard let retrievedContent = requests.first?.content else { return }
        
        let content = Content()
        
        //populate content
        content.sound = retrievedContent.sound
        content.userInfo = retrievedContent.userInfo
        content.categoryIdentifier  = retrievedContent.categoryIdentifier
        content.body = retrievedContent.body
        content.attachments = retrievedContent.attachments
        
        let timerName = timer.note
        
        let timerColorName = timer.color.displayName
        
        content.title = self.notificationTitle(timerName, timerColorName)
        
        content.categoryIdentifier = retrievedContent.categoryIdentifier
        let requestID = content.userInfo["timerIdentifier"] as! String
        
        let initialTimeInterval = retrievedContent.userInfo["triggerTimeInterval"] as! TimeInterval
        let adjustedTimeInterval = initialTimeInterval - momentOfStickyNoteSet.timeIntervalSince(retrievedContent.userInfo["date"] as! Date)
        
        let adjustedTrigger = UNTimeIntervalNotificationTrigger(timeInterval: adjustedTimeInterval, repeats: false)
        let newRequest = UNNotificationRequest(identifier: requestID, content: content, trigger: adjustedTrigger)
        
        try await UNUserNotificationCenter.current().add(newRequest)
    } //4
    
    func updateColor(for timer:Bubble?) async {
        guard
            let timer,
            timer.isTimer,
            timer.state == .running
        else { return }
                
        let center = UNUserNotificationCenter.current()
        
        let retrievedRequests = await center.pendingNotificationRequests()
        
        guard
            let retrievedContent = retrievedRequests.first?.content
        else { return }
        
        guard let requestID = retrievedContent.userInfo["timerIdentifier"] as? Int64 else { return }
        
        let content = Content()
        
        //populate content
        content.sound = retrievedContent.sound
        content.userInfo = retrievedContent.userInfo
        content.categoryIdentifier  = retrievedContent.categoryIdentifier
        content.body = retrievedContent.body
        
        if let image = self.image(for: timer.color.name) { content.attachments = [image]
        }
        
        let name = timer.note
        let color = timer.color.displayName
        
        content.title = self.notificationTitle(name, color)
        
        content.categoryIdentifier = retrievedContent.categoryIdentifier
        
        let initialTimeInterval = retrievedContent.userInfo["triggerTimeInterval"] as! TimeInterval
        let adjustedTimeInterval = initialTimeInterval - Date.now.timeIntervalSince(retrievedContent.userInfo["date"] as! Date)
        
        let adjustedTrigger = UNTimeIntervalNotificationTrigger(timeInterval: adjustedTimeInterval, repeats: false)
        
        let newRequest = UNNotificationRequest(
            identifier: String(requestID),
            content: content,
            trigger: adjustedTrigger
        )
        
        try? await UNUserNotificationCenter.current().add(newRequest)
    }
    
    // MARK: - Helpers
    //attachment images
    private func image(for color:String?) -> UNNotificationAttachment? {
        
        guard let url = Bundle.main.url(forResource: color, withExtension: "png") else { return nil }
        guard let color = color else { return nil }
        
        return try? UNNotificationAttachment(identifier:color, url:url, options:nil)
    }
    
    private func notificationTitle(_ name:String?, _ colorName:String) -> String {
        let timerDone = "Done!"
        
        if let name {
            return name + " " + timerDone
        }
        
        return colorName + " " + timerDone
    }
    
    //MARK: - Others
    private lazy var options:UNAuthorizationOptions = [.alert, .sound, .badge, .carPlay]
    
    //MARK: - Init Deinit
    static let shared = NotificationScheduler()
    private init() { }
}

extension NotificationScheduler {
    struct CategoryName {
        static let zeroTimer = "zeroTimer" //timer has ended
        static let runningTimer = "runningTimer"
        static let snooze = "snooze"
    }
    
    struct BubbleMirror:Sendable {
        let rank:Int
        let color:Bubble.Color
        var name:String?
        let initialClock:TimeInterval
        let currentClock:TimeInterval
        var startDelayDuration:TimeInterval?
        
        init(_ rank: Int,
             _ color: Bubble.Color,
             _ name: String? = nil,
             _ initialClock: TimeInterval,
             _ currentClock: TimeInterval,
             _ startDelayDuration:TimeInterval? = nil) {
            
            self.rank = rank
            self.color = color
            self.name = name
            self.initialClock = initialClock
            self.currentClock = currentClock
            self.startDelayDuration = startDelayDuration
        }
    }
}
