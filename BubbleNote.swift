//
//  BubbleNote.swift
//  EZ
//
//  Created by Cristian Lapusan on 19.04.2025.
//

import Foundation
import SwiftData

@Model
final class BubbleNote {
    @Attribute(.unique) var note:String
    var bubble:Bubble?
    
    var date = Date.now
    
    init(text:String, bubble: Bubble? = nil) {
        self.note = text
        self.bubble = bubble
    }
}

@Model
final class LapNote {
    @Attribute(.unique) var note:String
    var lap:Lap?
    var bubble:Bubble?
    
    var date = Date.now
    
    init(text:String, lap: Lap? = nil, bubble:Bubble? = nil) {
        self.note = text
        self.lap = lap
        self.bubble = bubble
    }
}

protocol Notable: AnyObject {
    var note:String? { get set }
}

extension Bubble : Notable {  }
extension Lap : Notable {  }
