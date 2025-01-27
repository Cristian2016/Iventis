//
//  BubbleAttributes.swift
//  EZ
//
//  Created by Cristian Lapusan on 09.03.2025.
//

import Foundation
import ActivityKit
import SwiftUI
import SwiftData

//both targets!
struct BannerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var timeStamp = Date()
        var color:String
        
        var name:String?
        var initialClock:TimeInterval
        var currentClock:TimeInterval
        var isTimer:Bool
        var isTimerDone = false
        var estimatedEnd:Date?
                
        var delay:TimeInterval? //start delay
        
        var isRunning:Bool
        
        var sessionClosed:Bool
        var interval:TimeInterval
    }

    var description = "Most Recently Used Counter"
}
