//
//  MovedSession.swift
//  EZ
//
//  Created by Cristian Lapusan on 17.05.2025.
//

import Foundation
import SwiftData

@Model
final class SessionMove {
    //what happens to child (Session) when parent (SessionMove) is deleted
    @Relationship(deleteRule: .nullify)
    var session:Session?
    
    @Relationship(deleteRule: .nullify)
    var sourceBubble:Bubble?
        
    @Relationship(deleteRule: .nullify)
    var targetBubble:Bubble?
        
    @Transient
    var sourceName:String {
        sourceBubble?.displayName ?? "Deleted"
    }
    
    @Transient
    var targetName:String {
        targetBubble?.displayName ?? "Deleted"
    }
    
    var date = Date.now
        
    var moveStatus:MoveStatus
    
    init(_ moveStatus:MoveStatus, for session:Session?, from sourceBubble:Bubble?, to targetBubble:Bubble?) {
        
        self.sourceBubble = sourceBubble
        self.targetBubble = targetBubble
        
        self.session = session
        
        self.moveStatus = moveStatus
        
        NotificationCenter.default.post(.moveHistoryWasCreated)
    }
}

extension SessionMove {
    enum MoveStatus: Int, Codable {
        case willMove
        case didMove
        
        @Transient
        var description:String {
            switch self {
                case .willMove: "willMove"
                default: "didMove"
            }
        }
    }
}

extension Notification {
    nonisolated(unsafe)
    static let moveHistoryWasCreated = Notification(name: Name("moveHistoryWasCreated"))
}

extension NSNotification.Name {
    static let moveHistoryWasCreated = NSNotification.Name("moveHistoryWasCreated")
}
