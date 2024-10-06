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
    
    ///hour minutes and fractional seconds. ex: 1h 3m 4,67s
    var hmfs: String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .abbreviated
        let rounded = self.rounded()
        
        //extract seconds from rounded
        let fractionalSeconds = self.truncatingRemainder(dividingBy: 60)
        let sec = String(format: "%.2f", fractionalSeconds) + "s"
        
        var hrMin = "" //only h:m
        
        if self >= 60 { //compute h:m only if more than 60sec
            hrMin = (formatter.string(from: rounded) ?? "") + " "
        }
        
        return hrMin + sec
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
        static let selectedPalette = "selectedPalette"
        
        static let showPlusButton = "showPlusButton"
        static let showHint = "showHint"
        static let showSave = "showSave"
        static let bigHeaders = "bigHeaders"
        static let tabs = "tabs"
        static let showPresets = "showPresets"
    }
}
  
