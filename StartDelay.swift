//
//  StartDelayLap.swift
//  EZ
//
//  Created by Cristian Lapusan on 19.02.2025.
//
//1 when running startDelay will end and counter starts. therefore sd.end == counter.start

import Foundation
import SwiftData

@Model
final class StartDelay {
    var bubble:Bubble?
    
    private(set) var estimatedEnd:Date? //1
    
    func updateEstimatedEnd(_ kind:EstimatedEndKind) {
        switch kind {
            case .set:
                guard let /* startDelay */ latestLap else { return }
                
                /* startDelay.currentClock */
                let estimatedEnd = latestLap.start.addingTimeInterval(currentClock)
                
                self.estimatedEnd = estimatedEnd
                
            case .reset:
                self.estimatedEnd = nil
        }
    }
    
    @Relationship(deleteRule: .cascade, inverse: \StartDelayLap.session)
    var laps = [StartDelayLap]() //1
    
    @Transient
    lazy var updater = Updater(self)
    
    private(set) var /* startDelay */ initialClock:TimeInterval
    var /* startDelay */ currentClock:TimeInterval
    
    func resetClocks() {
        currentClock = 0.0
        initialClock = 0.0
    }
    
    @Transient
    var state:State {
        guard !laps.isEmpty else { return .brandNew(initialClock) }
        
        if let estimatedEnd {
            let remaining = currentClock - elapsedSince(latestLap?.start ?? .now)
            
            let isOverrunning = estimatedEnd < .now
            return isOverrunning ? .overrunning(remaining) : .running(remaining)
        } else {
            return laps.isEmpty ? .brandNew(initialClock) : .paused(currentClock)
        }
    }
    
    @Transient
    var wasComputed = false
    
    //compare previousState (state) to what is expected .now
    @Transient
    var expectedState:State {
        guard isRunning else { return state }
        
        let end = estimatedEnd ?? .now
        
        let isDone = end < .now
        
        if isDone {
            let overspill = Date.now.timeIntervalSince(end)
            return .overrunning(overspill)
        } else {
            let remaining = end.timeIntervalSince(.now)
            return .running(remaining)
        }
    }
    
    @Transient
    var latestLap:StartDelayLap? {
        guard !laps.isEmpty else { return nil }
        
        return laps.sorted { $0.start < $1.start }.last
    }
    
    @Transient
    var isRunning:Bool { estimatedEnd != nil }
    
    //MARK: -
    init(duration:TimeInterval, bubble:Bubble) {
        self.initialClock = duration
        self.currentClock = duration
        
        self.bubble = bubble
    }
}

extension StartDelay {
    private func elapsedSince(_ date:Date) -> TimeInterval {
        Date.now.timeIntervalSince(date)
    }
    
    enum State:Equatable {
        case brandNew(_ initialClock: TimeInterval)
        case paused(_ currentClock: TimeInterval)
        case running(_ remaining: TimeInterval)
        case overrunning(_ overspill: TimeInterval) //sdDone
    }
    
    enum EstimatedEndKind {
        case set
        case reset
    }
}
