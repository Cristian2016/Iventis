//
//  Updater1.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 10.12.2024.
//

import Foundation
import Observation

///updates time components
@Observable
final class ComponentsUpdater: @unchecked Sendable {
    private let center = NotificationCenter.default
    weak var bubble:Bubble?
    
    static let done = "Done!"
    
    private let precisionTimer = PrecisionTimer()
    
    init(bubble: Bubble) {
        self.bubble = bubble
        self.isRunning = bubble.isRunning
    }
    
    private var token:Any?
    
    //MARK: - Public
    var h = ""
    var m = ""
    var s = ""
        
    var isRunning:Bool
    
    func stopObserve() {
        if let token {
            center.removeObserver(token)
            self.token = nil
            isRunning = false
                        
            startFrom = nil
            startFromComputedAt = nil
        }
    }
    
    func toggle() {
        if token == nil {
            startObserve()
        } else {
            stopObserve()
            refresh()
        }
    }
    
    private var progress = TimeInterval(-1)
        
    ///refresh time components: hr, min, sec. startObserve() if bubble isRunning and NOT overdue
    func refresh(_ isOverdue:Bool = false) {//mQ
        guard let bubble else { return }
        
        if bubble.state == .killed && h == Self.done { return }
        
        //overdue
        if isOverdue || bubble.state == .killed {
            stopObserve()
            
            self.h = Self.done
            self.m = ""
            self.s = ""
            
            return
        }
        
        //not overdue paused and running
        if !bubble.isRunning {
            //make sure progress is not set multiple times
            if progress == bubble.currentClock { return }
            
            progress = bubble.currentClock
            print("progress \(bubble.currentClock)")
            
            DispatchQueue.global().async {//bQ
                let components = self.progress.hMS
                
                self.hr = components.hr
                self.min = components.min
                self.sec = components.sec
                
                let h = self.hr == 0 ? "" : String(components.hr) + ":"
                let m = String(components.min) + ":"
                let s = String(format: "%.2d", components.sec)
                
                DispatchQueue.main.async {//mQ
                    self.h = h
                    self.m = m
                    self.s = s
                }
            }
        }
        else { //bubble is running
            let totalDuration = bubble.latestSession?.totalDuration ?? 0
            let isTimer = bubble.isTimer
            let grandTotal = bubble.grandTotal
            
            DispatchQueue.global().async {
                let total = !isTimer ? totalDuration + self.elapsedSinceLastStart : grandTotal - (totalDuration + self.elapsedSinceLastStart)
                
                let components = total.hMS
                
                self.hr = components.hr
                self.min = components.min
                self.sec = components.sec
                
                let h = self.hr == 0 ? "" : String(components.hr) + ":"
                let m = String(components.min) + ":"
                let s = String(format: "%.2d", components.sec)
                
                DispatchQueue.main.async {
                    self.h = h
                    self.m = m
                    self.s = s
                    
                    self.startObserve()
                }
            }
        }
    }
    
    //MARK: -
    private func startObserve() {//🟩
        guard let bubble, let totalDuration = bubble.latestSession?.totalDuration, token == nil else { return }
        
        isRunning = true
        
        startFromComputedAt = .now
        startFrom = bubble.isRunning ? totalDuration + elapsedSinceLastStart : totalDuration
        
        token = center.addObserver(forName: .signalTimer, object: nil, queue: nil) {[weak self] _ in
            guard let self, let bubble = self.bubble else { return }
            
            bubble.isTimer ? self.timerTask() : self.task()
        }
    }
    
    //start adding 1 from
    private var startFrom:TimeInterval!
    private var startFromComputedAt:Date!
    
    private var rawRemaining = TimeInterval(1000) {
        didSet {
            if rawRemaining <= 1 {
                precisionTimer.executeAction(after: .now() + .milliseconds(Int(rawRemaining*1000))) {
                    self.refreshForTimerKilled()
                    
                    Task {@MainActor in
                        await ViewModel.shared.killTimer(self.bubble)
                    }
                }
            }
        }
    }
    
    ///each second at signal
    private func task() {//bQueue
        let delta = Date.now.timeIntervalSince(startFromComputedAt)
        let raw = startFrom + delta
        //        print("task raw \(raw)")
        let total = Int(raw.rounded())
        let sec = total%60
        
        let increaseMinutes = total > 0 && sec == 0
        if increaseMinutes {
            self.min = (self.min + 1)%60
            let m = String(self.min) + ":"
            
            DispatchQueue.main.async {
                self.m = m
            }
        }
        
        let increaseHours = (total > 0 && total%3600 == 0)
        self.sec = sec
        let s = String(format: "%.2d", self.sec)
        
        DispatchQueue.main.async {
            self.s = s
        }
        
        if increaseHours {
            self.hr += 1
            let h = self.hr == 0 ? "" : String(self.hr) + ":"
            
            DispatchQueue.main.async {
                self.h = h
            }
        }
    } //stopwatch only
    
    //timer only
    private func timerTask() {//bQueue
        let delta = Date.now.timeIntervalSince(startFromComputedAt)
        
        //how far has timer progressed already
        let progress = startFrom + delta
        
        //how much duration left
        rawRemaining = bubble!.grandTotal - progress
        let remaining = Int(rawRemaining.rounded())
        
        let sec = remaining%60
        
        let decreaseMinutes = sec == 59 && rawRemaining > 0
        if decreaseMinutes {
            self.min = self.min == 0 ? 59 : (self.min - 1)%60
            let m = String(self.min) + ":"
            
            DispatchQueue.main.async {
                self.m = m
            }
        }
        
        self.sec = sec
        
        //do NOT display negative seconds
        let s = sec < 0 ? "00" : String(format: "%.2d", self.sec)
        
        DispatchQueue.main.async {
            self.s = s
        }
        
        let decreaseHours = min == 59 && sec == 59 && rawRemaining > 59*60
        if decreaseHours {
            self.hr -= 1
            let h = self.hr == 0 ? "" : String(self.hr) + ":"
            
            DispatchQueue.main.async {
                self.h = h
            }
        }
    }
    
    func refreshForTimerRepeat() {
        let progress = bubble?.currentClock ?? 0
        
        DispatchQueue.global().async {//bQ
            let components = progress.hMS
            
            self.hr = components.hr
            self.min = components.min
            self.sec = components.sec
            
            let h = self.hr == 0 ? "" : String(components.hr) + ":"
            let m = String(components.min) + ":"
            let s = String(format: "%.2d", components.sec)
            
            DispatchQueue.main.async {//mQ
                self.h = h
                self.m = m
                self.s = s
            }
        }
    }
    private func refreshForTimerKilled() {
        stopObserve()
        
        Task {@MainActor [self] in
            h = Self.done
            m = ""
            s = ""
        }
    }
    func refreshForReset() {
        stopObserve()
        
        isRunning = false //⚠️ why?
        
        let initialClock = bubble?.initialClock ?? 0
        
        DispatchQueue.global().async {//bQ
            let components = initialClock.hMS
            
            self.hr = components.hr
            self.min = components.min
            self.sec = components.sec
            
            let h = self.hr == 0 ? "" : String(components.hr) + ":"
            let m = String(components.min) + ":"
            let s = String(format: "%.2d", components.sec)
            
            DispatchQueue.main.async {//mQ
                self.h = h
                self.m = m
                self.s = s
            }
        }
    }
    
    //MARK: -
    private var hr = 0
    private var min = 0
    private var sec = 0
    
    private var elapsedSinceLastStart:TimeInterval {
        guard let start = bubble?.latestLap?.start else { return 0 }
        return Date.now.timeIntervalSince(start)
    }
}
