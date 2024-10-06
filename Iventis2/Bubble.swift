//
//  Untitled.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//1 do not use @Relationship on both sides
//2 fixes crash on bubble.delete??

import SwiftData
import Foundation
import SwiftUI

@Model final class Bubble {
    @Relationship(deleteRule: .cascade, inverse: \Session.bubble)
    var sessions = [Session]() //1
    
    var markedForDeletion = false //2
    
    @Transient
    lazy var updater = ComponentsUpdater(bubble: self)
            
    //MARK: -
    var created = Date.now
    var rank:Int
        
    var kind = Kind.stopwatch
    
    var grandTotal = TimeInterval(0)
    var initialClock = TimeInterval(0)
    var currentClock = TimeInterval(0)
    
    var selectedTab = SelectedTab.minutes
    
    var color = Color.red
    var favoriteDate:Date?
    var hasCalendar = false
    var name:String?
    
    var startDelay = TimeInterval(0)
    
    @Transient
    var latestSession:Session? {
        sessions.sorted { $0.created < $1.created }.last
    }
    
    @Transient
    var latestLap:Lap? {
        latestSession?.latestLap
    }
        
    //MARK: -
    init(_ kind:Kind, _ color:Color) {
        if case Kind.timer(limit: let limit) = kind {
            self.kind = kind
            
            self.grandTotal = limit
            self.initialClock = limit
            self.currentClock = limit
        }
        
        self.color = color
        self.rank = UserDefaults.generateRank()
    }
    
    //MARK: -
    deinit {
//        print("\(color.displayName) deinit")
    }
    
    //MARK: -
    func toggleFavorite() {
        withAnimation {
            favoriteDate = favoriteDate == nil ? .now : nil
        }
        try? modelContext?.save()
    }
    
    func toggleCalendar() {
        self.hasCalendar.toggle()
    }
}

extension Bubble {
    @Transient
    var state:State {
        if isTimer && currentClock <= 0 { return .killed }
        
        if latestSession == nil {
            return .brandNew
        } else {
            return latestLap?.isClosed ?? false ? .paused : .running
        }
    }
    
    @Transient
    var isTimer:Bool {
        if case Kind.stopwatch = kind {
            return false
        } else {
            return true
        }
    }
    
    @Transient
    var isRunning:Bool {
        state == .running
    }
    
    @Transient
    var isBrandNew:Bool {
        state == .brandNew
    }
    
    enum Kind:Codable {
        case stopwatch
        case timer(TimeInterval)
    }
    
    enum Color:String, CaseIterable, Codable {
        case aqua, darkPurple, magenta, blue, blue2, byzantium, yellow, black, sourCherry, gray, green, grayBlue, orange, pink, purple, claret, slateBlue, blackCherry, ultramarine, cayenne, metallicBlue, mocha, lightGray, brown, red, goldRust, dustyRose, siri
        
        var name:String { rawValue + "1" }
        
        var displayName:String {
            switch self {
                case .aqua: return "Aqua"
                case .darkPurple: return "Aubergine"
                case .magenta: return "Magenta"
                case .blue: return "Blue"
                case .brown: return "Brown"
                case .byzantium: return "Byzantium"
                case .cayenne: return "Cayenne"
                case .gray: return "Gray"
                case .goldRust: return "Gold Rust"
                case .black: return "Black"
                case .green: return "Green"
                case .mocha: return "Mocha"
                case .orange: return "Orange"
                case .pink: return "Pink"
                case .purple: return "Purple"
                case .red: return "Red"
                case .slateBlue: return "Slate Blue"
                case .sourCherry: return "Cherry"
                case .ultramarine: return "Ultramarine"
                case .yellow: return "Yellow"
                case .metallicBlue: return "Gray Blue"
                case .grayBlue: return "Cerulean"
                case .lightGray: return "Light Gray"
                case .blue2: return "Cobalt Blue"
                case .dustyRose: return "Dusty Rose"
                case .claret: return "Claret"
                case .blackCherry: return "Black Cherry"
                case .siri: return "White"
            }
        }
    }
    
    enum State:Codable {
        case brandNew
        case running
        case paused
        case killed //timers only
    }
    
    enum SelectedTab:String, Codable {
        case minutes = "Minutes"
        case recents = "Recents"
    }
}

extension Int {
    var str:String {
        String(self)
    }
}
