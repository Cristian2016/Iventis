//
//  Session.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 02.11.2024.
//1 calendar event.identifier. if user wants to delete session and its calendar event, eventIdentifier id needed
//2 used in #Predicate in BacgroundActor method

import Foundation
import SwiftData

@Model
final class Session {
    var day:Day?

    //MARK: -
    var bookmarked = false
    
    var markedForDeletion = false
                
    @Relationship(deleteRule: .cascade, inverse: \RunMode.session)
    var runModes:[RunMode]?
    
    var moveStatus:SessionMove.MoveStatus?
    
    //MARK: -
    @Transient
    var runModeCount:Int {
        runModes?.endIndex ?? 0
    }
    
    var isExpanded = true
        
    @Transient
    var alone:Bool {
        day?.sessionCount == 1
    }
    
    @Transient
    var lapCount:Int {
        runModes?.reduce(0) { $0 + $1.lapCount } ?? 0
    }
    
    @Transient
    var hasEvent:Bool {
        eventIdentifier != nil
    }
    
    @Transient
    var hasPlaceholderEvent:Bool { //23
        guard let eventIdentifier else {
            return false
        }
        
        return eventIdentifier.contains("placeholder")
    }
    
    var eventIdentifier:String? //1
    
    ///placeholder events have 'placeholder' suffix attached
    @Transient
    var strippedEventID:String? {
        guard var eventIdentifier else { return nil }
        
        if eventIdentifier.contains("placeholder") {
            eventIdentifier.removeLast(11)
        }
        
        return eventIdentifier
    }
        
    var openDate = Date.now
    var closeDate:Date?
    
    @Transient
    var isClosed:Bool {
        closeDate != nil
    }
    
    var isArchived = false //is moved into archive when user opens new session
                
    init(day: Day? = nil) {
        self.day = day
    }
    
    //accumulated duration of all closed laps
    var duration = TimeInterval(0)
        
    func duration(_ kind:UpdateKind, by duration:TimeInterval?) {
        let value = duration ?? 0.0
        
        switch kind {
            case .decrease:
                self.duration -= value

            default:
                self.duration += value
        }
    }
    
    enum UpdateKind {
        case increase
        case decrease
    }
    
    @Transient
    var latestRunMode:RunMode? {
        guard let runModes else { return nil }
        
        let sorted = runModes
            .filter { !$0.markedForDeletion }
            .sorted(by: { $0.created < $1.created })
        
        return sorted.last
    }
            
    deinit {
//        print("Session deinit")
    }
}

extension Session {
    @Transient
    var isLatest:Bool {
        day?.bubble?.latestSession == self
    }
    
    @Transient
    var firstRunMode:RunMode? {
        runModes?.sorted { $0.created > $1.created }.last
    }
    
    @Transient
    var hasOnlyOneRunMode:Bool {
        guard let runModes else { return false }
        
        if runModes.isEmpty {
            return false
        } else {
            return runModes.first == runModes.last
        }
    }
    
    @Transient
    var hasNoLaps:Bool { lapCount == 0 }
    
    func delete(_ runMode:RunMode) {
        modelContext?.delete(runMode)
    }
    
    @Transient
    var eventNotes:String? {
        runModes?
            .sorted { $0.created > $1.created }
            .compactMap { $0.eventNotes }
            .reduce("Total: \(duration.hmsh)") { $0.appending("\n\($1)") }
    }
    
    @Transient
    var latestNote:String? {
        runModes?
            .sorted { $0.created > $1.created }
            .compactMap { $0.latestNote }
            .first
    }
}
