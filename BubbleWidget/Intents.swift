//
//  ActivityIntent.swift
//  Eventify
//
//  Created by Cristian Lapusan on 11.02.2024.
// Intents only work if both targets enabled: Eventify and Widgets

import Foundation
import ActivityKit
import AppIntents
import MyPackage
import Combine
import UserNotifications

struct ToggleBubbleIntent: LiveActivityIntent {
    static let title:LocalizedStringResource = "ToggleBubble"
    static let authenticationPolicy = IntentAuthenticationPolicy.alwaysAllowed
    
    @MainActor
    func perform() async throws -> some IntentResult {
        NotificationCenter.default.post(
            name: Notification.Name("toggleBubble"),
            object: nil
        )
        
        return .result()
    }
}

struct StartDelayIntent: LiveActivityIntent {
    static let title:LocalizedStringResource = "StartDelay"
    static let authenticationPolicy = IntentAuthenticationPolicy.alwaysAllowed
    
    //⚠️ fucking intent parameters!!!!
    @Parameter(title: "startDelay")
    var startDelay: TimeInterval?
    
    init(startDelay: TimeInterval?) {
        self.startDelay = startDelay
    }
    
    init() {}
    
    @MainActor
    func perform() async throws -> some IntentResult {
        guard let startDelay else { return .result() }
        
        Timer.publish(every: startDelay, on: .main, in: .common)
            .autoconnect()
            .sink { _ in
                NotificationCenter.default.post(
                    name: Notification.Name("toggleBubble"),
                    object: nil
                )
                Self.anycancellable = []
            }
            .store(in: &Self.anycancellable)
        
        return .result()
    }
    
    nonisolated(unsafe) static var anycancellable:Set<AnyCancellable> = []
}
