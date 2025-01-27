//
//  Updater1.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 10.12.2024.
//1 overspill is the negative remaining

import Foundation
import Observation

extension StartDelay {
    ///updates start delay button. SDButton shows countdown in seconds
    @Observable
    final class Updater: @unchecked Sendable {
        private let precisionTimer = PrecisionTimer()
        private let center = NotificationCenter.default
        
        private weak var bubble:Bubble?
        private let startDelay:StartDelay
        
        private var currentClock:TimeInterval {
            startDelay.currentClock
        }
        
        private var token:Any?
        
        //MARK: -
        private let initialClock:TimeInterval
        
        //MARK: - Public
        var display:String?
        
        func toggle() {
            if token == nil {
                start()
                startDelay.updateEstimatedEnd(.set)
            } else {
                pause()
                startDelay.updateEstimatedEnd(.reset)
            }
            
            //estimatedEnd must be stored
            let context = bubble?.modelContext
            try? context?.save()
        }
        
        func end() {
            if let token {
                //start counter, if needed. not needed if bubble.isTimer and overdue before appLaunch
                center.removeObserver(token)
            }
            self.token = nil
        }
        
        //MARK: -
        private var remaining = TimeInterval(1000) {
            didSet {
                if remaining <= 1 {
                    precisionTimer.executeAction(after: .now() + .milliseconds(Int(remaining*1000))) { [weak self] in
                        self?.end()
                        self?.startBubble()
                    }
                }
            }
        }
                
        private func startBubble() {
            DispatchQueue.main.async {
                ViewModel.shared.start(self.bubble)
            }
        }
        
        //MARK: -
        //updates each second at timer signal
        private func task() {
            guard let estimatedEnd = startDelay.estimatedEnd else { return }
            
            remaining = estimatedEnd.timeIntervalSince(.now)
            let display = String(format: "%.0f", remaining)
                        
            DispatchQueue.main.async {
                self.display = display
            }
        }
        
        //MARK: -
        private func start() {
            guard token == nil else { return }
                        
            token = center.addObserver(forName: .signalTimer, object: nil, queue: nil) {[weak self] _ in
                self?.task()
            }
        }
        
        private func pause() {
            if let token {
                center.removeObserver(token)
                self.token = nil
            }
            remaining = currentClock
            display = String(format: "%.2f", remaining)
        }
        
        func setup(_ expectedState:StartDelay.State?) { /* 2 */
            guard let expectedState else { return }
            
            switch expectedState {
                case .brandNew:
                    self.display = String(format: "%.0f", initialClock)
                    
                case .paused:
                    display = String(format: "%.2f", currentClock)
                    
                case .running(remaining: let remaining):
                    display = String(format: "%.0f", remaining)
                    start()
                    
                case .overrunning(overspill: _): //starts counter
                    startBubble()
            }
        }
        
        //MARK: -
        init?(_ startDelay:StartDelay?) { /* 2 */
            guard let startDelay else { return nil }
            
            self.bubble = startDelay.bubble
            self.startDelay = startDelay
            self.initialClock = startDelay.initialClock
            
            //only when user sets startDelay
            self.display = String(format: "%.0f", initialClock)
        }
        
        deinit {
            print("Updater deinit")
        }
    }
}

extension StartDelay.Updater {
    var isRunning:Bool {
        token != nil
    }
}
