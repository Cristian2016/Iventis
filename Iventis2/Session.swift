//
//  Session.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 02.11.2024.
//

import Foundation
import SwiftData

@Model
final class Session {
    @Relationship(deleteRule: .cascade, inverse: \Lap.session)
    var laps = [Lap]()
    
    var bubble:Bubble?
    
    var created = Date.now
    var isClosed = false
            
    init(bubble: Bubble? = nil) {
        self.bubble = bubble
    }
    
    //accumulated duration of all closed laps
    var totalDuration = TimeInterval(0)
    
    @Transient
    var latestLap:Lap? {
        laps.sorted { $0.start < $1.start }.last
    }
    
    deinit {
//        print("Session deinit")
    }
}
