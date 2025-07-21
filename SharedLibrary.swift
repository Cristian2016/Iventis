//
//  SharedLibrary.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 20.07.2025.
//

import Foundation

extension UserDefaults {
    nonisolated(unsafe) static let shared = UserDefaults(suiteName: .appGroupName)!
}

extension String {
    static let appGroupName = "group.com.Iventis2"

    static let appGroup = "group.com.9Y4P937TQP.Iventis"
    static let cloudKitContainerIdentifier = "iCloud.com.Iventis1"

    ///AppStorage keys
    struct Storage {
        static let calMenuExpanded = "calMenuExpanded"

        static let firstEverBubbleCreated = "firstEverBubbleCreated13"

        static let showActiveSessionLabel = "showActiveSessionLabel"

        static let showLapTimes = "showLapTimes1"
        static let shortStartDate = "shortSessionStartDate1"
        static let showDebugger = "showDebugger1"

        static let showPlusButton = "showPlusButton"

        static let showSessionStartDate = "showSessionDate1"
        static let showSessionEndDate = "showSessionEndDate"

        static let useDarkPanels = "useDarkPanels"
    }
}
