//
//  Day.swift
//  EZ
//
//  Created by Cristian Lapusan on 19.03.2025.
//

import Foundation
import SwiftData

@Model
final class Day {
    var bubble:Bubble?
        
    @Relationship(deleteRule: .cascade, inverse: \Session.day)
    var sessions:[Session]?
    
    var markedForDeletion = false
    
    //MARK: -
    @Transient
    var sessionCount:Int {
        sessions?.endIndex ?? 0
    }
    
    @Transient
    var alone:Bool {
        bubble?.dayCount == 1
    }
    
    @Transient
    var lapCount:Int {
        sessions?.reduce(0) { $0 + $1.lapCount } ?? 0
    }
        
    func prepareSessionsForDeletion() {
        sessions?.forEach { $0.markedForDeletion = true }
    }
    
    func delete(_ kind:SessionDeleteKind) {
        switch kind {
            case .one(let session):
                guard let session else { return }
                session.markedForDeletion = true
                
                modelContext?.delete(session)
                
            case .all:
                prepareSessionsForDeletion()
                
                let id = self.persistentModelID
                let predicate = #Predicate<Session> {
                    $0.day?.persistentModelID == id
                }
                try? modelContext?.delete(model: Session.self, where: predicate)
        }
    }
    
    var date:Date
    
    @Relationship(.unique)
    var string:String
    
    @Transient
    var hasEvents:Bool {
        let eventifiedSession = sessions?.first { $0.hasEvent }
        return eventifiedSession != nil
    }
    
    init(bubble: Bubble? = nil) {
        self.bubble = bubble
        
        let now = Date.now
        self.date = now
        self.string = now.day
    }
}

extension Day {
    @Transient
    var latestSession:Session? {
        sessions?
            .sorted { $0.openDate < $1.openDate }
            .last
    }
    
    @Transient
    var isLatest:Bool {
        self == bubble?.latestDay
    }
    
    @Transient
    var isToday:Bool {
        date.day == Date.now.day
    }
    
    enum SessionDeleteKind {
        case one(Session?)
        case all
    }
}
