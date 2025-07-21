//
//  Untitled.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//1 do not use @Relationship on both sides
//2 fixes crash on bubble.delete??
//⚠️ if not ended, it will start bubble

import SwiftData
import Foundation
import SwiftUI
import EventKit

extension String {
    struct Hint {
        static let counterNote = "Long tap here."
    }
}

@Model
final class Bubble {
    func hintToNote() {
        if !UserDefaults.shared.bool(forKey: .Hint.counterNote) {
            note = .Hint.counterNote
            UserDefaults.shared.set(true, forKey: .Hint.counterNote)
        }
    }

    //send events to this calendar, instead of default calendar
    var matchingCalID:String?

    var upnextLapNote:String?
    
    @Transient
    lazy var updater = Updater(bubble: self)
    
    //MARK: -
    //nullify: when bubble is deleted, BubbleNote.bubble is set to nil
    @Relationship(deleteRule: .nullify, inverse: \BubbleNote.bubble)
    var bubbleNotes:[BubbleNote]? //1
    
    @Relationship(deleteRule: .nullify, inverse: \LapNote.bubble)
    var lapNotes:[LapNote]? //1
    
    @Relationship(deleteRule: .cascade, inverse: \Day.bubble)
    var days:[Day]? //1
    
    @Relationship(deleteRule: .cascade, inverse: \StartDelay.bubble)
    var startDelay:StartDelay?
    
    //MARK: -
    @Transient
    var isFirstDay = false
    
    @Transient @MainActor
    lazy var settings = Settings()
    
    var markedForDeletion = false
    
    @Transient
    var expectedState1:ExpectedState?
    
    //MARK: -
    var created = Date.now
    var rank:Int
    
    private(set) var kind = Kind.stopwatch
    private(set) var kindChangeID:UUID
    func changeKind(to newKind:Kind) {
        self.kind = newKind
        self.kindChangeID = UUID()
    }
    
    var initialClock = TimeInterval(0)
    var currentClock = TimeInterval(0)
    
    var selectedTab = SelectedTab.presets
    
    var color = Color.red
    var favoriteDate:Date?
    var hasCalendar = false
    var note:String?
    
    //MARK: -
    init(_ kind:Kind, _ color:Color) {
        if case Kind.timer(limit: let limit) = kind {
            self.kind = kind
            
            self.initialClock = limit
            self.currentClock = limit
        }
        
        self.kindChangeID = UUID()
        self.color = color
        self.rank = UserDefaults.generateRank()
    }
    
    //MARK: -
    deinit {
        //print("\(color.displayName) deinit")
    }
    
    //MARK: -
    func resetCurrentClock() {
        currentClock = isTimer ? initialClock : 0.0
    }
}

extension Bubble {
    func removeStartDelay() {
        if let startDelay {
            startDelay.updater?.end() //⚠️
            self.startDelay = nil

            let rank = rank

            let predicate = #Predicate<StartDelay> {
                $0.bubble?.rank == rank
            }
            try? modelContext?.delete(model: StartDelay.self, where: predicate)

            //⚠️ no need to save context since context will be saved one level higher, in the parent function. this is a child function
        }
    }
    
    func markAllDaysForDeletion() {
        days?.forEach { $0.markedForDeletion = true }
    }
    
    func delete(_ kind:DayDeleteKind) {
        switch kind {
            case .one(let day):
                guard let day else { return }
                modelContext?.delete(day)
                
            default:
                let rank = self.rank //pule mături noi
                let predicate = #Predicate<Day> { $0.bubble?.rank == rank }
                try? modelContext?.delete(model: Day.self, where: predicate)
        }
    }
    
    @Transient
    var hasOnlyOneSession:Bool {
        sessionCount == 1
    }
    
    @Transient
    var state:State {
        if isTimer && currentClock <= 0 { return .timerIsDone }
        
        if latestDay == nil {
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
    var isKilled:Bool {
        state == .timerIsDone
    }
    
    @Transient
    var isRunning:Bool {
        state == .running
    }
    
    @Transient
    var isBrandNew:Bool {
        state == .brandNew
    }
    
    @Transient
    var dayCount:Int { days?.endIndex ?? 0 }
    
    @Transient
    var latestSessionNotUsed:Bool {
        latestSession?.duration == 0
    }
    
    @Transient
    var receivesSessions:Bool {
        state == .brandNew || (latestSession?.isClosed ?? true)
    }
    
    @Transient
    var sessionCount:Int {
        days?.reduce(0) { $0 + $1.sessionCount } ?? 0
    }
    
    @Transient
    var lapCount:Int {
        days?.reduce(0) { $0 + $1.lapCount } ?? 0
    }
    
    @Transient
    var latestDay:Day? {
        days?.sorted { $0.date < $1.date }.last
    }
    
    @Transient
    var latestSession:Session? {
        latestDay?.latestSession
    }
    
    @Transient
    var latestRunMode:RunMode? {
        latestDay?.latestSession?.latestRunMode
    }
    
    @Transient
    var latestLap:Lap? {
        latestRunMode?.latestLap
    }
    
    @Transient
    var displayName:String {
        note ?? color.displayName
    }
    
    enum DayDeleteKind {
        case one(Day?)
        case allDays
    }
    
    //add equatable if you want kind to cause view animation
    enum Kind:Codable, Equatable {
        case stopwatch
        case timer(TimeInterval)

        var describe:String {
            switch self {
                case .stopwatch: "Stopwatch"
                case .timer(let duration): "\(duration.hms)"
            }
        }

        var describeLong:String {
            switch self {
                case .stopwatch: "Stopwatch"
                case .timer(let duration): "\(duration.hms) Timer"
            }
        }
    }
    
    enum Color:String, CaseIterable, Codable {
        case mint, aubergine, magenta, blue, cobalt, byzantium, raspberry, black, gray, sky, pink, cerulean, orange, burgundy, purple, orchid, slateBlue, green, ultramarine, cayenne, grayBlue, mocha, lightGray, brown, red, goldRust, claret, siri
        
        var name:String { rawValue + "1" }
        
        var displayName:String {
            switch self {
                case .mint: return "Mint"
                case .aubergine: return "Aubergine"
                case .magenta: return "Magenta"
                case .blue: return "Aqua"
                case .brown: return "Brown"
                case .byzantium: return "Byzantium"
                case .cayenne: return "Cayenne"
                case .gray: return "Gray"
                case .black: return "Black"
                case .green: return "Green"
                case .mocha: return "Mocha"
                case .orange: return "Orange"
                case .pink: return "Pink"
                case .purple: return "Purple"
                case .red: return "Red"
                case .slateBlue: return "Slate Blue"
                case .raspberry: return "Raspberry"
                case .ultramarine: return "Indigo"
                case .sky: return "Blue"
                case .grayBlue: return "Livid"
                case .cerulean: return "Cerulean"
                case .cobalt: return "Cobalt"
                case .claret: return "Claret"
                case .burgundy: return "Burgundy"
                case .siri: return "Siri"
                case .lightGray: return "Granite"
                case .orchid: return "Orchid"
                case .goldRust: return "Gold Rust"
            }
        }
        
        var fontColor:SwiftUI.Color {
            switch self {
                case .siri: return .siriFont
                default: return .white
            }
        }
    }
    
    enum State:Codable {
        case brandNew
        case paused
        case running
        case timerIsDone //timers only
        case timerIsDoneBeforeAppLaunch //timers only
    }
    
    struct ExpectedState {
        let state:State
        let value:TimeInterval //progress for stopwatch, remaining for timer
        
        init(_ state: State, _ value: TimeInterval) {
            self.state = state
            self.value = value
        }
    }
    
    enum SelectedTab:String, Codable {
        case presets = "Presets"
        case recents = "Recents"
    }
}

extension Bubble {
    @Transient
    var elapsedSinceLastStart:TimeInterval {
        let latestStart = startDelay?.estimatedEnd ?? (latestLap?.start ?? .now)
        return Date.now.timeIntervalSince(latestStart)
    }
    
    ///both running or notRunning timers
    @Transient
    var totalProgress:TimeInterval {
       savedProgress + elapsedSinceLastStart
    }
    
    //timers only
    @Transient
    var totalRemaining:TimeInterval? {
        guard isTimer else { return nil }
        return initialClock - totalProgress
    }
    
    ///notRunning
    @Transient
    var savedProgress:TimeInterval {
        let isCurrentSessionClosed = latestDay?.latestSession?.isClosed ?? false
        let isCurrentRunModeArchived = latestRunMode?.isArchived ?? false
        
        guard !isCurrentSessionClosed else { return 0.0 }
        guard !isCurrentRunModeArchived else { return 0.0 }
        
        return latestRunMode?.duration ?? 0.0
    }
    
    @Transient
    var expectedState:ExpectedState {
        //no start delay
        guard let startDelayEstimatedEnd = startDelay?.estimatedEnd else {
            if state == .paused || state == .brandNew {
                return ExpectedState(state, currentClock)
            }
            
            if state == .timerIsDone {
                return ExpectedState(state, currentClock)
            }
                
            if isTimer {
                let theState = totalRemaining! < 0 ? State.timerIsDone : state
                return ExpectedState(theState, totalRemaining ?? 0.0)
            } else {
                return ExpectedState(state, totalProgress)
            }
        }
        
        //with start delay
        if isTimer {
            let timerEstimatedEnd = startDelayEstimatedEnd.addingTimeInterval(currentClock)
            
            if timerEstimatedEnd < .now {
                return ExpectedState(.timerIsDoneBeforeAppLaunch, initialClock)
            } else {
                return ExpectedState(state, totalRemaining ?? 0.0)
            }
        } else {
            if startDelayEstimatedEnd < .now {
                return ExpectedState(.running, totalProgress)
            } else {
                return ExpectedState(state, totalProgress)
            }
        }
    }
    
    @Transient
    var latestSessionHasEvent:Bool {
        latestDay?.latestSession?.hasEvent ?? false
    }
}

extension Bubble {
    @Observable @MainActor
    class Settings {
        var allowStartDelayButtonTransition = true
    }
    
    func printBubble(_ message:String? = nil) {
        print("""
                message \(message ?? "no message")
                days \(dayCount), sessions \(sessionCount)
                initialClock \(initialClock)
                currentClock \(currentClock)
                isTimer \(isTimer)
                elapsedSinceLastStart \(elapsedSinceLastStart)
                state \(state)
            """)
    }
}
