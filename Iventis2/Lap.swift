//
//  Lap.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 02.11.2024.
//1 fuckingID convinces SwiftUI to redraw, even when using a backgroundContent YESSSS :)

import Foundation
import SwiftData
import SwiftUI

@Model
final class Lap {
    var session:Session?
    
    //MARK: -
    private(set) var start = Date.now
    private(set) var pause:Date?
    private(set) var duration:TimeInterval?
                
    @Transient
    var isClosed:Bool {
        duration != nil
    }
    
    //set pause and compute duration
    func close(_ estimatedPause:Date? = nil) {
        pause = estimatedPause ?? Date()
        duration = pause!.timeIntervalSince(start)
    }
    
    init(session:Session? = nil) {
        self.session = session
    }
    
    deinit {
//        print("Lap deinit")
    }
}

extension Lap {
    enum Kind:Codable {
        case timer
        case stopwatch
    }
}

extension ModelContext {
    func tryDelete(_ obj:(any PersistentModel)?) {
        guard let obj else { return }
        self.delete(obj)
    }
    
    func trySave() {
        if self.hasChanges {
            try? self.save()
        }
    }
}
