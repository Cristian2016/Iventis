//
//  RunMode.swift
//  EZ
//
//  Created by Cristian Lapusan on 05.02.2025.
//

import SwiftData
import Foundation

@Model
final class RunMode {
    var session:Session?
    
    @Relationship(deleteRule: .cascade, inverse: \Lap.runMode)
    var laps:[Lap]?
    
    func prepareLapsForDeletion() {
        laps?.forEach { $0.markedForDeletion = true }
    }
    
    //MARK: -
    var created = Date.now

    var kind:Kind
    var isArchived = false //closes if timer is killed or if user changes counter
    var timerKilled = false
    
    var duration = TimeInterval(0)
    
    var markedForDeletion = false
    
    @Transient
    var lapCount:Int {
        laps?.endIndex ?? 0
    }
    
    @Transient //am I the only runMode
    var alone:Bool {
        session?.runModeCount == 1
    }
    
    func duration(_ kind:UpdateKind, by duration:TimeInterval?) {
        let value = duration ?? 0.0
        
        switch kind {
            case .increase:
                self.duration += value
            default:
                self.duration -= value
        }
    }
    
    private(set) var kindChangeID:UUID?
    
    enum UpdateKind {
        case increase
        case decrease
    }
      
    //MARK: -
    init(_ session:Session? = nil) {
        self.session = session
        let initialClock = session?.day?.bubble?.initialClock ?? 0.0
        self.kind = initialClock == 0 ? .stopwatch : .timer(initialClock)
        
        //uses bubble.kind.id to know it belongs to which kind
        self.kindChangeID = session?.day?.bubble?.kindChangeID
    }
}

extension RunMode {
    @Transient
    var eventNotes:String? {
        eventNotesArray
            .reduce("") { $0.appending("\n\($1)") }
    }
    
    @Transient
    var eventNotesArray:[String] {
        laps?
            .sorted { $0.start > $1.start }
            .compactMap { $0.eventNotes }
        ?? []
    }
    
    @Transient
    var hasOnlyOneLap:Bool {
        lapCount == 1
    }
    
    @Transient
    var latestLap:Lap? {
        laps?.sorted { $0.start < $1.start }.last
    }
    
    @Transient
    var firstLap:Lap? {
        laps?.sorted { $0.start > $1.start }.last
    }
    
    @Transient
    var isRunning:Bool {
        session?.day?.bubble?.isRunning ?? false
    }
    
    @Transient
    var latestNote:String? {
        laps?
            .sorted { $0.start > $1.start }
            .compactMap { $0.note }
            .first
    }
    
    @Transient
    var isLatest:Bool {
        session?.latestRunMode == self
    }
    
    func delete(_ kind:LapDeleteKind) {
        switch kind {
            case .one(let lap):
                guard let lap else { return }
                
                lap.markedForDeletion = true
                                
                timerKilled = false
                modelContext?.delete(lap)
                
            default:
                let id = self.persistentModelID
                let predicate = #Predicate<Lap>{
                    $0.runMode?.persistentModelID == id
                }
                
                try? modelContext?.delete(model: Lap.self, where: predicate)
        }
    }
    
    enum LapDeleteKind {
        case one(Lap?)
        case allLaps
    }
    
    enum Kind:Codable {
        case stopwatch
        case timer(TimeInterval) //0.0 for stopwatch
    }
}
