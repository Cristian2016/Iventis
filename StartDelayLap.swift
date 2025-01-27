//
//  StartDelayLap.swift
//  EZ
//
//  Created by Cristian Lapusan on 02.03.2025.
//

import Foundation
import SwiftData

@Model
final class StartDelayLap {
    var session:StartDelay?
    
    private(set) var start = Date.now
    private(set) var end:Date?
    private(set) var duration:TimeInterval?
    
    //for ex. estimate if app launches
    func close(overspill:TimeInterval? = nil) {
        guard end == nil else {
            return
        }
        
        if let overspill {
            end = .now.addingTimeInterval(overspill)
        } else {
            end = .now
        }
        
        duration = end?.timeIntervalSince(start)
    }
    
    @Transient
    var isRunning:Bool {
        end == nil
    }
    
    init(_ session:StartDelay) {
        self.session = session
    }
}
