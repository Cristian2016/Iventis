//
//  BackgroundActor.swift
//  EZ
//
//  Created by Cristian Lapusan on 26.04.2025.
//

import Foundation
import SwiftData

@ModelActor
final actor BackgroundActor {
    func createSampleNotes(isCounter:Bool) {
        
        if isCounter {
            let notes = [
                "🌳 Out", "🤓 Read", "Work", "Gym", "☕️ Break"
            ]
            
            notes.forEach {
                modelContext.insert(BubbleNote(text: $0))
            }
        } else {
            let notes = [
                "🏃‍♂️‍➡️ Run", "🌤️ Walk", "🛍️ Mall", "🍏 Groceries", "☕️ Break"
            ]
            
            notes.forEach {
                modelContext.insert(LapNote(text: $0))
            }
        }
        
        try? modelContext.save()
    }
    
    typealias PI = PersistentIdentifier
    
    typealias ExpectedState = Bubble.ExpectedState
    typealias SDExpectedState = StartDelay.State
    
    func perform(closure: @escaping (ModelContext) -> ()) {
        closure(modelContext)
    }
    
    func move(_ sessionID:PI, to targetBubbleID:PI?) {
        guard
            let targetBubbleID,
            let session = self[sessionID, as: Session.self],
            let targetBubble = self[targetBubbleID, as: Bubble.self]
        else { return }
        
        guard
            let sourceDay = session.day,
            session.isClosed else { return }
                    
        //--------------------------------------
        let day = session.day?.date.day
        let targetDay = targetBubble.days?.filter { $0.date.day == day }.first
        let source = session.day?.bubble
        
        let sessionMove = SessionMove(.didMove, for: session, from: source, to: targetBubble)
        session.moveStatus = .didMove
        modelContext.insert(sessionMove)
        
        let theDay:Day?
        if targetDay == nil {
            theDay = Day(bubble: targetBubble) //set
            
            theDay?.date = sourceDay.date
            theDay?.string = sourceDay.date.day
            targetBubble.days?.append(theDay!)
        } else {
            theDay = nil //reset
        }
        
        session.day = targetDay ?? theDay
        session.day?.bubble = targetBubble
        targetDay?.sessions?.append(session)
         
        saveContext()
        
        let isSourceDayEmpty = sourceDay.sessions?.isEmpty ?? true
        if isSourceDayEmpty {
            let dayID = sourceDay.persistentModelID
            delete(day: dayID)
        }
        
        let sessionID = session.persistentModelID
        updateEvent(.title, for: sessionID)
    }
    
    func checkSessionsToMove() {
        let descriptor = FetchDescriptor<SessionMove>()
        let allSessionMoves = try? modelContext.fetch(descriptor)
        
        let willMoves = allSessionMoves?.filter { $0.moveStatus == .willMove && $0.session != nil }
        
        guard let willMoves else { return }
        
        willMoves.forEach {
            if $0.session!.isClosed {
                if let targetBubble = $0.targetBubble, targetBubble.receivesSessions {
                    
                    let sessionID = $0.session!.persistentModelID
                    let targetID = $0.targetBubble?.persistentModelID
                    
                    modelContext.delete($0)
                    
                    move(sessionID, to: targetID)
                }
            }
        }
        
        saveContext()
    }
    
    func run(closure: () async -> ()) async {
        await closure()
    }
    
    func saveContext() {
        if modelContext.hasChanges {
            try? modelContext.save()
        }
    }
    
    func showLatestMoveState() -> Bool {
        let sort = SortDescriptor(\SessionMove.date, order: .reverse)
        let descriptor = FetchDescriptor(sortBy: [sort])
        
        do {
            let moveStates = try modelContext.fetch(descriptor)
            guard let latestMoveState = moveStates.first else { return false }
            
            return latestMoveState.moveStatus == .willMove ? true : false
        } catch {
            return false
        }
    }
    
    //unused
    func delete(bubble id: PI) {
        guard let bubble = self[id, as: Bubble.self] else { return }
        modelContext.delete(bubble)
        try? modelContext.save()
    }
    
    func delete(day id: PI) {
        guard let day = self[id, as: Day.self] else { return }
        
        let bubble = day.bubble
        bubble?.delete(.one(day))
        try? modelContext.save()
    }
    
    func removeSessionMove(for session:Session) {
        let sessionID = session.persistentModelID
        let predicate = #Predicate<SessionMove> { $0.session?.persistentModelID == sessionID }
        try? modelContext.delete(model: SessionMove.self, where: predicate)
        
        saveContext()
    }
        
    func createPlaceholder(for sessionID:PI) -> String? {
        guard
            let session = self[sessionID, as: Session.self]
        else { return nil }
        
        let eventID = CalManager.shared.createPlaceholder(for: session)
        return eventID
    }
    
    func createEvent(for sessionID:PI) {
        guard let session = self[sessionID, as: Session.self] else { return }
        CalManager.shared.createEvent(for: session)
    }
    
    func updateEvent(_ reason:CalManager.RefreshReason, for sessionID:PI) {
        guard let session = self[sessionID, as: Session.self] else { return }
        CalManager.shared.updateEvent(reason, for: session)
    }
    
    func removeEvent(for sessionID:PI) {
        guard let session = self[sessionID, as: Session.self] else { return }
        CalManager.shared.removeEvent(for: session)
    }
        
    func handleExpectedState(_ bubbleID:PI) -> (ExpectedState, SDExpectedState?) {
        guard let bubble = self[bubbleID, as: Bubble.self]
        else { return (.init(.brandNew, 0.0), nil) }
        
        let expectedState = bubble.expectedState
        var sdState:SDExpectedState?
        
        if let sdExpectedState = bubble.startDelay?.expectedState {
            sdState = sdExpectedState
        }
        
        if expectedState.state == .timerIsDone {
            let _ = killTimer(bubble)
        }
        
        if expectedState.state == .timerIsDoneBeforeAppLaunch {
            killTimerBeforeAppLaunch(bubble)
        }
        
        return (expectedState, sdState)
    }
    
    func willEnterForeground(_ bubbleID:PI) -> Bool {
        guard let bubble = bubble(for: bubbleID) else { return false }
        
        //if stopwatch, totalRemaining is nil
        if let totalRemaining = bubble.totalRemaining, totalRemaining <= 0 {
            return killTimer(bubble)
        }
        
        return false
    }
    
    private func bubble(for bubbleID:PI) -> Bubble? {
        self[bubbleID, as: Bubble.self]
    }
        
    func day(for bubble:Bubble) -> Day? {
        guard let currentDay = bubble.latestDay else {
            return Day(bubble: bubble)
        }
        
        guard currentDay.string == Date.now.day else {
            return Day(bubble: bubble)
        }
        
        return currentDay
    }
    
    func killTimerBeforeAppLaunch(_ bubble:Bubble) {
        if bubble.state == .timerIsDone {
            bubble.resetCurrentClock()
            //state will transition from .timerIsDone to .pause
        }
        
        let day = day(for: bubble)
        let session = bubble.latestSession ?? Session(day: day)
        
        //if laps belong together, do not create new runMode
        let newRunMode = bubble.currentClock == bubble.initialClock
        
        let runMode = newRunMode ? RunMode(session) : bubble.latestRunMode
        
        //startDelayEnd is lap.start
        let startDelayEstimatedEnd = bubble.startDelay?.estimatedEnd
        let lap = Lap(runMode: runMode, startDelayEstimatedEnd)
        let end = startDelayEstimatedEnd?.addingTimeInterval(bubble.currentClock)
        lap.close(end)
        
        let lapDuration = bubble.currentClock //remainingDuration
        
        modelContext.insert(lap)
        
        //remove any startdelay
        bubble.removeStartDelay()
        
        //update durations after inserting lap
        bubble.latestSession?.duration(.increase, by: lapDuration)
        bubble.latestRunMode?.duration(.increase, by: lapDuration)
        
        //changes bubble.state to killed
        bubble.currentClock = 0
        
        saveContext()
    }
    
    func killTimer(_ bubble:Bubble) -> Bool {
        guard bubble.state != .timerIsDone else { return false }
        
        //delta is time elapsed between lastStart and endDate
        let currentRunModeDuration = bubble.latestRunMode?.duration ?? 0.0
        let remaining = bubble.initialClock - currentRunModeDuration
        
        let currentLap = bubble.latestLap
        let endDate = currentLap?.start.addingTimeInterval(remaining)
        
        currentLap?.close(endDate)
        bubble.latestRunMode?.timerKilled = true
        
        //update durations
        let lapDuration = currentLap?.duration
        bubble.latestSession?.duration(.increase, by: lapDuration)
        bubble.latestRunMode?.duration(.increase, by: lapDuration)
        
        //changes bubble.state to killed
        bubble.currentClock = 0
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    private func removeMoveSession(for bubble:Bubble) {
        let bubbleID = bubble.persistentModelID
        let predicate = #Predicate<SessionMove> { $0.targetBubble?.persistentModelID == bubbleID || $0.sourceBubble?.persistentModelID == bubbleID}
        
        try? modelContext.delete(model: SessionMove.self, where: predicate)
        try? modelContext.save()
    }
    
    func resetBubble(_ id:PI) {
        guard let bubble = bubble(for: id) else { return }
        
        removeMoveSession(for: bubble)
        
        bubble.currentClock = bubble.initialClock
        bubble.delete(.allDays)

        bubble.removeStartDelay()

        saveContext()
    }
    
    struct KillState {
        let shouldKill:Bool
        let value:TimeInterval //progress for stopwatch, remaining for timer
        
        var description:String {
            "should kill \(shouldKill) " + value.hms
        }
    }
}
