//
//  HybridLap.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 04.02.2025.
//

import Foundation
import SwiftData

@Model
final class Lap {
    var runMode:RunMode?
    
    //MARK: -        
    var start = Date.now
    var pause:Date?
    var duration:TimeInterval?
    
    var markedForDeletion = false
    
    var note:String? //Notable pr
    
    func close(_ estimatedPause:Date? = nil) {
        //make sure pause and duration are set exactly once!
        guard pause == nil else { return }
        
        pause = estimatedPause ?? .now
        duration = pause!.timeIntervalSince(start)
    }
    
    //start is usually .now, and computed if startdelay
    init(runMode:RunMode? = nil, _ computedStart:Date? = nil) {
        //used for startDelay
        if let computedStart {
            self.start = computedStart
        }
        
        self.runMode = runMode
        
        let bubble = runMode?.session?.day?.bubble
        if let existingNote = bubble?.upnextLapNote {
            note = existingNote
            bubble?.upnextLapNote = nil
        }
    }
}

extension Lap {
    //MARK: - small helpers
    @Transient //am I the only lap?
    var alone:Bool {
        runMode?.lapCount == 1
    }
    
    @Transient
    var isClosed:Bool { duration != nil }
    
    @Transient
    var hasNote:Bool { note != nil }
    
    @Transient
    var isLatest:Bool { self == runMode?.session?.day?.bubble?.latestLap }
    
    @Transient
    var eventNotes:String? {
        guard let duration else { return nil }
        
        let dur = duration.hmsh
        let note = note ?? ""
        let startPause = start.hm + " - " + pause!.hm
        
        return "\(dur) | \(note)\n\(startPause)"
    }
}
