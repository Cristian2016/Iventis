//
//  Updater1.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 10.12.2024.
// print("* remaining \(remaining) estimatedSDEnd \(estimatedSDEnd.timeDecimal) timerEnd \(estimatedSDEnd.addingTimeInterval(remaining).timeDecimal), now \(Date.now.timeDecimal)")
//1 updates time components for running cell, but does not call Updater.start
//2 what is stored in database. ex: user pauses counter, session and runMode.durations get updated

import Foundation
import Observation
import MyPackage

extension Bubble {
    typealias KillState = BackgroundActor.KillState
    
    /// updates hours, minutes, seconds on bubbleCell.display
    @Observable
    final class Updater: @unchecked Sendable {
        private let center = NotificationCenter.default
        weak var bubble:Bubble?
        
        static let done = "Done!"
        
        private let precisionTimer = PrecisionTimer()
        
        private var token:Any?
        
        //MARK: - Public
        //timeComponents used by bubble
        var display = "|"
        var smallDisplay = "0:00"
                
        var isRunning:Bool {
            get {
                !(token == nil)
            }
            
            set {
                
            }
        }
        
        func toggle() {
            if token == nil {
                start()
            } else {
                stop()
                refresh(.isNotRunning)
            }
        }
        
        func start() {//🟩
            guard token == nil else { return }
                        
            smallDisplay = "0:00" //right before signal
                        
            token = center.addObserver(forName: .signalTimer, object: nil, queue: nil) {[weak self] _ in
                guard let self, let bubble else { return }
                
                self.smallDisplayTask()
                bubble.isTimer ? self.timerTask() : self.stopwatchTask()
            }
        }
        
        func stop() {
            if let token {
                center.removeObserver(token)
                self.token = nil //reset
                self.smallDisplay = "0:00"
            }
        }
        
        //MARK: -
        //timers only
        private var remainingDuration = TimeInterval(-1000) {
            didSet {
                if remainingDuration <= 1 {
                    let id = bubble?.persistentModelID
                    
                    let deadline = DispatchTime.now() + .milliseconds(Int(remainingDuration * 1_000))
                    
                    precisionTimer.executeAction(after: deadline) { [weak self] in
                        self?.refresh(.timerKilled)
                        
                        DispatchQueue.main.async {
                            let _ = ViewModel.shared.kill(id)
                        }
                    }
                }
            }
        }
        
        private var savedProgress:TimeInterval {
            guard let bubble else { return -888 }
            
            let isCurrentSessionClosed = bubble.latestSession?.isClosed ?? false
            let isCurrentRunModeArchived = bubble.latestRunMode?.isArchived ?? false
            
            guard !isCurrentSessionClosed else { return 0.0 }
            guard !isCurrentRunModeArchived else { return 0.0 }
            
            return bubble.latestRunMode?.duration ?? 0.0
        } //2
        
        ///each second at signal
        private func stopwatchTask() {//bQueue
            let progressAtSignal = savedProgress + elapsedSinceLastStart
            let components = progressAtSignal.durationComponents
            
            DispatchQueue.main.async {
                self.display = components
            }
        }
        
        private func smallDisplayTask() {
            let progressAtSignal = elapsedSinceLastStart
            let components = progressAtSignal.durationComponents
            
            DispatchQueue.main.async {
                self.smallDisplay = components
            }
        }
        
        //timer only
        private func timerTask() {//bQueue
            let progressAtSignal = savedProgress + elapsedSinceLastStart
            
            remainingDuration = (bubble?.initialClock ?? 0.0) - progressAtSignal
            
            let components = remainingDuration.durationComponents
            
            DispatchQueue.main.async {
                self.display = components
            }
        }
        
        func refreshForCounterChange() {
            stop()
            
            let initialClock = bubble?.initialClock
            
            Task.detached {
                let components = initialClock?.durationComponents ?? "pula"
                Task {@MainActor in
                    self.display = components
                }
            }
        }
        
        private var elapsedSinceLastStart:TimeInterval {
            guard let start = bubble?.latestLap?.start else { return 0 }
            let value = Date.now.timeIntervalSince(start)
            return value
        }
                
        //user started timer, killed app, timer finished, user opened the app again
        private var timerDonePrematurely:Bool {
            guard let bubble, bubble.isTimer else { return false }
            
            if
                let estimatedSDEnd = bubble.startDelay?.estimatedEnd {
                
                let remaining = bubble.totalRemaining ?? 0.0
                
                if estimatedSDEnd.addingTimeInterval(remaining) <= .now {
                    //force create new runMode
                    bubble.latestRunMode?.isArchived = true
                    
                    let session = bubble.latestSession ?? Session(day: bubble.latestDay)
                    
                    let runMode = RunMode(session)
                    
                    //estimated lap
                    let lap = Lap(runMode: runMode, estimatedSDEnd)
                    
                    let progress = bubble.initialClock - savedProgress //❓
                    let pause = estimatedSDEnd.addingTimeInterval(progress)
                    lap.close(pause)
                    
                    bubble.modelContext?.insert(lap)
                    
                    //update durations
                    let lapDuration = lap.duration ?? 0.0
                    session.duration(.increase, by: lapDuration)
                    runMode.duration(.increase, by: lapDuration)
                    
                    bubble.currentClock = 0.0
                    runMode.timerKilled = true
                    
                    //⚠️ never forget to reset value
                    bubble.startDelay?.updateEstimatedEnd(.reset)
                    bubble.removeStartDelay() //❓ you sure???
                    
                    try? bubble.modelContext?.save()
                    
                    return true
                }
                 
                return false
            }
            
            return false
        }
        
        func refresh1(_ reason:RefreshReason, _ value:TimeInterval) {
            switch reason {
                case .runningSnapshot: //✅
                    //value is progress for stowatch and remaining for timers
                    let display = value.durationComponents
                    
                    DispatchQueue.main.async {
                        self.display = display
                    }
                    
                case .notRunningSnapshot:
                    guard let bubble else { return }
                    
                    if value > bubble.currentClock && bubble.isTimer {
                        DispatchQueue.main.async {
                            self.display = Self.done
                        }
                        return
                    }
                    
                    DispatchQueue.global().async {//bQ
                        let components = value.durationComponents
                        
                        DispatchQueue.main.async {//mQ
                            self.display = components
                        }
                    }
                    
                default:
                    break
            }
        }
        
        func refresh(_ reason:RefreshReason) {
            guard let bubble else { return }
            
            switch reason {
                case .runningSnapshot:
                    //update for running bubbles
                    let totalProgress = savedProgress + elapsedSinceLastStart
                    
                    let value = bubble.isTimer ? bubble.initialClock - totalProgress : totalProgress
                    
                    //⚠️ will it fix negative timer?
                    if value < 0 {
                        DispatchQueue.main.async {
                            self.display = Self.done
                            return
                        }
                    }
                    
                    let display = value.durationComponents
                    
                    DispatchQueue.main.async {
                        self.display = display
                    }
                    
                case .isNotRunning:
                    stop()
                    
                    let totalProgress = savedProgress
                    
                    let delta = bubble.isTimer ? bubble.initialClock - totalProgress : totalProgress
                    let display = delta.durationComponents
                    
                    DispatchQueue.main.async {
                        self.display = display
                    }
                    
                case .timerKilled:
                    stop()
                    
                    DispatchQueue.main.async {
                        self.display = Self.done
                    }
                    
                case .reset: //ok ✔︎
                    stop()
                    
                    let initialClock = bubble.initialClock
                    
                    DispatchQueue.global().async {//bQ
                        let components = initialClock.durationComponents
                        
                        DispatchQueue.main.async {//mQ
                            self.display = components
                        }
                    }
                    
                case .notRunningSnapshot:
                    let isTimer = bubble.isTimer
                    let initialClock = bubble.initialClock
                    
                    DispatchQueue.global().async {//bQ
                        let components = (isTimer ? initialClock - self.savedProgress : self.savedProgress).durationComponents
                        
                        DispatchQueue.main.async {//mQ
                            self.display = components
                        }
                    }
                    
                case .sdStart(advance: let advance):
                    let isTimer = bubble.isTimer
                    let initialClock = bubble.initialClock
                    
                    DispatchQueue.global().async {//bQ
                        let components = (isTimer ? initialClock - self.savedProgress - advance : self.savedProgress + advance).durationComponents
                        
                        DispatchQueue.main.async {//mQ
                            self.display = components
                        }
                    }
                    
                case .repeatTimer:
                    let initialClock = bubble.initialClock
                    
                    DispatchQueue.global().async {//bQ
                        let time = initialClock.durationComponents
                        
                        DispatchQueue.main.async {//mQ
                            self.display = time
                        }
                    }
            }
        }
        
        func setup(_ expectedState:(Bubble.ExpectedState)) {
            switch expectedState.state {
                case .running:
                    //running stopwatch or timer
                    refresh1(.runningSnapshot, expectedState.value)
                    start()
                case .brandNew, .paused:
                    refresh(.isNotRunning)
                default:
                    refresh1(.notRunningSnapshot, expectedState.value)
            }
        }
        
        //MARK: -
        init(bubble: Bubble) { /* 1 */
            self.bubble = bubble
        }
    }
    
    enum RefreshReason {
        case timerKilled //will stop updater
        case notRunningSnapshot
        case runningSnapshot //1
        case isNotRunning
        case reset
        case repeatTimer
        case sdStart(advance:TimeInterval)
    }
}

extension TimeInterval {
    static let componentsFormatter:DateComponentsFormatter = {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        return formatter
    }()
    
    nonisolated(unsafe) static var dateComponents = DateComponents()
    
    var durationComponents1:String {
        Self.dateComponents.second = Int(self.rounded(.toNearestOrEven))
        return Self.componentsFormatter.string(from: Self.dateComponents) ?? "-u"
    }
    
    var durationComponents:String {
        let value = Int(self.rounded(.toNearestOrEven))
        let isUnderOneMinute = value < 60
        Self.dateComponents.second = value
        
        return isUnderOneMinute ? "0:\(String(format: "%.2d", value))" : Self.componentsFormatter.string(from: Self.dateComponents) ?? "-u"
    }
}
