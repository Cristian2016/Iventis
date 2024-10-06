//
//  RecentDuration.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 17.11.2024.
//

import Foundation
import SwiftData

//⚠️ Not related to BUbble. Declare it in Schema or else it will not show up!

@Model
final class RecentDuration {
    var lastUsed = Date.now
    
    @Attribute(.unique) var value:TimeInterval
    
    init(value:TimeInterval) {
        self.value = value
    }
}
