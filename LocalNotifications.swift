//
//  Coordinator.swift
//  Time Bubbles
//
//  Created by Cristian Lăpușan on Thu  25.02.2021.
//1 conform UNNotificationRequest to Sendable
//2 user pauses the timer, so scheduled notification will be removed
//3 ex: 10 minutes timer started. notification scheduled at 10 min after start
//4 user changes bubble.name, notification must be updated
//⚠️ Notifications do not show by default when app in foreground. Iventis needs an appdelegate and must implement method userNotificationCenter willPresent

import Foundation
import UserNotifications
import UIKit
import CoreData
import SwiftUI
import MyPackage

extension  LocalNotifications {
    typealias Action = UNNotificationAction
    typealias Content = UNMutableNotificationContent
    typealias Category = UNNotificationCategory
}

extension UNNotificationRequest : @unchecked @retroactive Sendable {  } //1

actor LocalNotifications {
    // MARK: - Public
    func requestPermission() {
        print(#function)
        let center = UNUserNotificationCenter.current()
        
       //check if user granted permission already
        
        center.requestAuthorization(options: options) {
            completed, error in
            
            if completed {
                print("requestAuthorization success")
            } else {
                print("requestAuthorization failed")
            }
        }
    }
    
    // FIXME: wrong logic
    func handleNotification(for bubble:Bubble) {
        if !bubble.isRunning {
            print(#function, "cancel")
            self.cancelNotification(for: bubble)
        } else {
            print(#function, "start")
            self.setNotification(for: bubble)
        }
    }
    
    func setNotification(for timer:Bubble?) {
        guard let timer, timer.isTimer, timer.currentClock > 0 else { return }
                
        let duration = timer.initialClock
        
        let timeInterval = timer.currentClock
        
        //1.notification content
        let content = Content()
        
        let sound = UNNotificationSound(named: UNNotificationSoundName("magic.mp3"))
        content.sound = sound
        content.userInfo = ["duration": Int(duration),
                            "sticky":timer.name ?? timer.color.displayName,
                            "color":timer.color.rawValue,
                            "timerIdentifier":timer.rank,
                            "date":Date(),
                            "triggerTimeInterval":timeInterval]
        
        content.categoryIdentifier = CategoryName.zeroTimer /* ⚠️  */
        
        let name = timer.name
        let color = timer.color.displayName
        
        content.title = notificationTitle(name, color)
        content.body = "Duration \(duration.timerTitle)"
        
        //if let image = image(for: color) { content.attachments = [image] }
        
        //2.trigger
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)
                
        //request with 1 and 2
        let request = UNNotificationRequest(identifier: String(timer.rank), content: content, trigger: trigger)
        
        //category with actions
        let zeroTimerCategory = Category(identifier: CategoryName.zeroTimer,
                                         actions: [],
                                         intentIdentifiers: [], /* Siri */
                                         options: [])
        
        let center = UNUserNotificationCenter.current()
        
        center.setNotificationCategories([zeroTimerCategory])
        center.add(request)
    } //3
    
    ///ex:user pauses timer
    func cancelNotification(for timer:Bubble) {
        let center = UNUserNotificationCenter.current()
        
        center.removePendingNotificationRequests(withIdentifiers: [String(timer.rank)])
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
        
        let timerName = timer.name
        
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
    
    func updateColor(for timer:Bubble) async throws {
        guard timer.isTimer, timer.state == .running else { return }
        
        let dateOfNameChange = Date()
        
        let center = UNUserNotificationCenter.current()
        
        let retrievedRequests = await center.pendingNotificationRequests()
        
        guard
            let retrievedContent = retrievedRequests.first?.content
        else { return }
        
        let content = Content()
        
        //populate content
        content.sound = retrievedContent.sound
        content.userInfo = retrievedContent.userInfo
        content.categoryIdentifier  = retrievedContent.categoryIdentifier
        content.body = retrievedContent.body
        
        // if let image = self.image(for: timer.color) { content.attachments = [image] }
        
        let name = timer.name
        let color = timer.color.displayName
        
        content.title = self.notificationTitle(name, color)
        
        content.categoryIdentifier = retrievedContent.categoryIdentifier
        guard let requestID = retrievedContent.userInfo["timerIdentifier"] as? Int64 else { return }
        
        let initialTimeInterval = retrievedContent.userInfo["triggerTimeInterval"] as! TimeInterval
        let adjustedTimeInterval = initialTimeInterval - dateOfNameChange.timeIntervalSince(retrievedContent.userInfo["date"] as! Date)
        let adjustedTrigger = UNTimeIntervalNotificationTrigger(timeInterval: adjustedTimeInterval, repeats: false)
        let newRequest = UNNotificationRequest(identifier: String(requestID), content: content, trigger: adjustedTrigger)
        
        try await UNUserNotificationCenter.current().add(newRequest)
    }
    
    // MARK: - Helpers
    //attachment images
    private func image(for color:String?) -> UNNotificationAttachment? {
        guard let url = Bundle.main.url(forResource: color, withExtension: "png") else { fatalError() }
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
    static let shared = LocalNotifications()
    private init() { }
}

extension LocalNotifications {
    struct CategoryName {
        static let zeroTimer = "zeroTimer" //timer has ended
        static let runningTimer = "runningTimer"
        static let snooze = "snooze"
    }
}
