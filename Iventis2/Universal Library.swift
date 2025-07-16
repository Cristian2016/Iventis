//
//  Universal Library.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 29.10.2024.
//

import Foundation

extension TimeInterval {
    ///hour minutes and seconds. Duration ex: 10h 30m 34s. Rounds seconds too
    var hms: String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = .abbreviated
        let rounded = self.rounded()
        return formatter.string(from: rounded) ?? ""
    }
}

//MARK: - Not Ready
extension String {
    func duration(hr:Int, min:Int, sec:Int) -> Self {
        .init(format: "%i:%02i:%02i", hr, min, sec)
    }
}

extension String {
    ///AppStorage keys
    struct Key {
        static let showLapStartEndTimes = "showLapStartEndTimes"
        
        static let selectedPalette = "selectedPalette"
        
        static let showSave = "showSave"
        static let showBottomHint = "showBottomHint"
        static let tabs = "tabs"
        static let showPresets = "showPresets"
        
        static let tabsControl = "tabsControl"
        static let controlSelection = "controlSelection"
        
        static let appPurchase = "appPurchaseDate2"
        static let optionPurchase = "optionPurchaseDate2"

        static let runModeExpanded = "runModeExpanded5"
        static let colorPaletteExpanded = "colorPaletteExpanded5"
        static let startDelayExpanded = "startDelayExpanded5"

        ///scheduledBannerKillDate
        static let bannerKill = "scheduledBannerKillDate"
    }
}

