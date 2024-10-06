//
//  Secretary.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//1 DurationPickerOverlay shows when a timer will be created, etc
//2
//3 ControlOverlay showing for Bubble

import Foundation
import Observation
import SwiftUI
import SwiftData

@Observable
final class Secretary: @unchecked Sendable {
    static var bannerRank:Int? {
        get { UserDefaults.shared.value(forKey: "bannerRank") as? Int }
        set {
            UserDefaults.shared.setValue(newValue, forKey: "bannerRank")
            DispatchQueue.main.async {
                NotificationCenter.default.post(Notification(name: .bannerRankChanged))
            }
        }
    }
        
    var sleepAllowed = false //displayed allowed to sleep
    
    var actionsOverlay:MenuOverlay.ActionKind?
    
    var path = [Bubble]()
    
    var showSave = false //DurationPicker
    
    //MARK: - Overlays
    private(set) var paletteShows = false
    
    //MARK: - DurationOverlay
    var manager:DurationPickerOverlay.Manager?
    func toggleDurationOverlay(_ manager:DurationPickerOverlay.Manager?) {
        if manager == nil {
            self.manager = nil
            stripOverlay()
        } else {
            withAnimation {
                self.manager = manager
            }
            
            overlays.append(.init(kind: .durationPicker, dismissAction: {self.manager = nil}))
        }
    }
    
    //MARK: - 
    private(set) var controlBubble:Bubble? //3
    private(set) var moreOptionsBubble:Bubble? //3
    
    func pallete(_ toggle:Toggle) {
        switch toggle {
            case .show:
                withAnimation {
                    paletteShows = true
                    overlays.append(.init(kind: .palette, dismissAction: {self.paletteShows = false}))
                }
                
            case .hide:
                if !paletteShows { return }
                stripOverlay()
        }
    }
    
    func control(_ toggle:Toggle, for bubble:Bubble? = nil) {
        switch toggle {
            case .show:
                controlBubble = bubble
                overlays.append(.init(kind: .control, dismissAction: {self.controlBubble = nil}))
            default:
                controlBubble = nil
                stripOverlay()
        }
    }
    
    func moreOptions(_ toggle:Toggle, for bubble:Bubble? = nil) {
        switch toggle {
            case .show:
                moreOptionsBubble = bubble
                overlays.append(.init(kind: .more, dismissAction: {self.moreOptionsBubble = nil}))
            default:
                moreOptionsBubble = nil
                stripOverlay()
        }
    }
            
    //MARK: - 2
    var overlays = [Overlay]()
    
    func stripOverlay() {
        guard !overlays.isEmpty else { return }
        
        switch overlays.last?.kind {
            case .palette:
                paletteShows = false
            case .durationPicker:
                manager = nil
            default: break
        }
        
        overlays.removeLast().dismissAction()
    }
    
    func setup() async -> Bool {
        await UIApplication.shared.isIdleTimerDisabled
    }
    
    init() {
        Task {
            sleepAllowed =  await !setup()
        }
    }
}

extension Secretary {
    enum Toggle {
        case show
        case hide
    }
    
    enum OverlayKind {
        case palette
        case durationPicker
        case control //delete, reset, change counter
        case more //change color and set delay
    }
    
    struct Overlay {
        let kind:OverlayKind
        let dismissAction:() -> ()
    }
}
