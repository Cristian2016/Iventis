//
//  ViewModel.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//1 do not use container as computed property. Container created each time ModelActor.init()
//2 bubble and theBubble must be refreshed! It's a shitshow
//⚠️1 batch delete! optionals on both sides. read more here: https://stackoverflow.com/questions/77814385/swiftdata-batch-delete-failed-due-to-mandatory-oto-nullify-inverse
//1 StartDelayButton start and pause
//2 StartDelay.Updater (at: .init() or remaining <= 1)

import Foundation
import Observation
import SwiftData
import MyPackage
import SwiftUI

@Observable @MainActor
final class ViewModel:Sendable {
    func report(_ modelContext:ModelContext) {
        delayExecution(.now() + 3.0) {
            let lapCount = try? modelContext.fetchCount(FetchDescriptor<Lap>())
            let sessionCount = try? modelContext.fetchCount(FetchDescriptor<Session>())
            let dayCount = try? modelContext.fetchCount(FetchDescriptor<Day>())
            let bubbleCount = try? modelContext.fetchCount(FetchDescriptor<Bubble>())
            
            print("there are \(lapCount ?? -1) laps, \(sessionCount ?? -1) sessions, \(dayCount ?? -1) days, \(bubbleCount ?? -1) bubbles")
        }
    }
    
    typealias ID = PersistentIdentifier
    
    func day(for bubble:Bubble) -> Day? {
        guard let currentDay = bubble.latestDay else {
            return Day(bubble: bubble)
        }
        
        guard currentDay.string == Date.now.day else {
            return Day(bubble: bubble)
        }
        
        return currentDay
    }
    
    static let appName = "EZ"
    
    typealias Mirror = NotificationScheduler.BubbleMirror
    typealias BannerMoment = LiveActivityManager.BannerMoment
    
    let secretary = Secretary()
    let center = NotificationCenter.default
    let notificationScheduler = NotificationScheduler.shared
    
    let calManager = CalManager.shared
    
    func removeNote(for bubble:Bubble) {
        UserFeedback.singleHaptic(.medium)
        bubble.note = nil
        try? bubble.modelContext?.save()
    }
    
    //if MoveState object exists and state is .markedToMove
    func showLatestSessionMove() async {
        let task = Task.detached { () -> Bool in
            let actor = BackgroundActor(modelContainer: self.container)
            return await actor.showLatestMoveState()
        }
        let show = await task.value
        
        if show {
            secretary.latestSessionMove(.show)
        }
    }
    
    //1 ⚠️ Wrong!
    let container: ModelContainer = {
        let schema = Schema(
            [Bubble.self, RecentDuration.self, SessionMove.self]
        )
        
        let configuration =
        ModelConfiguration(schema: schema,
                           groupContainer: .identifier(.appGroupName),
                           cloudKitDatabase: .automatic)
        
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    ///discard if needed
    private func discardDetailView() {
        if !secretary.path.isEmpty {
            withAnimation { secretary.path = [] }
        }
    }
    
    //MARK: -
    let signalTimer = SignalTimer()
    
    var signalTimerRuns:Bool {
        signalTimer.state == .resumed
    }
    
    ///toggles signalTimer. Its handler posts .signalTimer notification every second
    func signalTimer(_ action:SignalTimer.Action) {
        switch action {
            case .start:
                if !signalTimerRuns {
                    signalTimer.perform(.start)
                }
            case .pause:
                if signalTimerRuns {
                    signalTimer.perform(.pause)
                }
        }
    }
    
    //MARK: - Model manipulation
    func createBubble(_ kind:Bubble.Kind, color: Bubble.Color) async -> ID? {
        let bubble = Bubble(kind, color)
        bubble.hintToNote()
        container.mainContext.insert(bubble)
        
        do {
            try container.mainContext.save()
            return bubble.persistentModelID
        } catch {
            return nil
        }
    }
    
    //works ✔︎
    func change(_ bubble:Bubble, to kind:Bubble.Kind) {
        let rank = bubble.rank
        
        pause(bubble)
        
        let content = kind == .stopwatch ? CircleConfirmationLabel.Content.stopwatch : .timer
        secretary.confirmation(show: content)
        
        withAnimation(.default.delay(0.3)) {
            bubble.changeKind(to: kind)
        }
        
        if case .timer(let initialClock) = kind { //timer
            bubble.initialClock = initialClock
            bubble.currentClock = initialClock
        } else { //stopwatch
            bubble.initialClock = 0.0
            bubble.currentClock = 0.0
        }
        
        bubble.latestRunMode?.isArchived = true
        
        let context = bubble.modelContext
        
        try? context?.save()
        
        //after context was saved
        bubble.updater.refreshForCounterChange()
        LiveActivityManager.shared.refresh(.change, for: bubble)
        
        Task.detached {
            await self.notificationScheduler.cancel(for: rank)
        }
    }
    
    func toggleCalendar(for bubbleID:ID) {
        Task.detached {
            let actor = BackgroundActor(modelContainer: self.container)
            await actor.perform { context in
                guard
                    let bubble = context.model(for: bubbleID) as? Bubble
                else { return }
                
                bubble.hasCalendar.toggle()
                try? context.save()
            }
        }
    }
    
    func toggleCal(for bubbleID:ID) {
        Task {
            await MainActor.run {
                let mainContext = container.mainContext
                
                guard
                    let bubble:Bubble = mainContext.registeredModel(for: bubbleID)
                else { return }
                
                bubble.hasCalendar.toggle()
                
                try? mainContext.save()
            }
        }
    }
    
    func toggleFavorite(for bubbleID:ID) {
        Task.detached {
            let actor = BackgroundActor(modelContainer: self.container)
            await actor.perform { context in
                guard
                    let bubble = context.model(for: bubbleID) as? Bubble
                else { return }
                
                bubble.favoriteDate = bubble.favoriteDate == nil ? .now : nil
                try? context.save()
            }
        }
    }
    
    //mainQueue
    func toggleFavorite(for bubble:Bubble) {
        let context = bubble.modelContext
        
        withAnimation {
            bubble.favoriteDate =
            bubble.favoriteDate == nil ? .now : nil
        }
        
        try? context?.save()
    }
    
    func removeMoveSession(for bubble:Bubble) {
        let bubbleID = bubble.persistentModelID
        let predicate = #Predicate<SessionMove> { $0.targetBubble?.persistentModelID == bubbleID || $0.sourceBubble?.persistentModelID == bubbleID}
        
        try? container.mainContext.delete(model: SessionMove.self, where: predicate)
        try? container.mainContext.save()
    }
    
    //MARK: - Deletes
    func delete(bubble:Bubble) {
        let rank = bubble.rank
        
        bubble.markedForDeletion = true
        
        removeMoveSession(for: bubble)
        
        removeAddNoteButton(for: bubble)
        bubble.updater.stop()
        removePlaceholderEvent(for: bubble)
        bubble.removeStartDelay()
        
        let hasBanner = Secretary.bannerRank == Int(bubble.rank)
        if hasBanner {
            Task {
                await LiveActivityManager.shared.killBanner()
            }
        }
        
        discardDetailView()
        
        let viewContext = bubble.modelContext
        viewContext?.delete(bubble)
        try? viewContext?.save()
        
        Task.detached {
            await self.setBannerRank(.reset(rank))
            await self.notificationScheduler.cancel(for: rank)
        }
    }
    
    func delete(day:Day) async {
        let bubble = day.bubble
        let id = day.id
        
        day.markedForDeletion = true
                
        removeAddNoteButton(for: bubble)
        
        // 🟢 mainQueue
        //if latest day, reset bubble.display and reset live activity banner for that bubble, if it exists
        
        let isOnlyDay = day.bubble?.dayCount == 1
        let isLatestDay = day.isLatest
        
        if isOnlyDay {
            await reset(day.bubble)
            return
        }
        
        shouldCancelNotification(for: day.latestSession)
        
        // 🔴 bQueue
        Task {
            let actor = BackgroundActor(modelContainer: self.container)
            await actor.delete(day: id)
            //context saves
        }
        
        // 🟢 mainQueue
        if isOnlyDay || isLatestDay {
            //⚠️ must introduce delay because of context save latency
            delayExecution(.now() + 0.05) {
                bubble?.updater.refresh(.reset)
                LiveActivityManager.shared.refresh(.reset, for: bubble)
            }
        }
    }
    
    private func removeSessionMoves(for session:Session) {
        let sessionID = session.persistentModelID
        let predicate = #Predicate<SessionMove> { $0.session?.persistentModelID == sessionID }
        
        try? container.mainContext.delete(model: SessionMove.self, where: predicate)
        
        if container.mainContext.hasChanges {
            try? container.mainContext.save()
        }
    }
    
    //new method
    func deleteSession(session:Session) async {
        guard
            let day = session.day,
            let bubble = day.bubble
        else { return }
        
        session.markedForDeletion = true
        
        removeSessionMoves(for: session)
        removeAddNoteButton(for: bubble)
        
        guard session.alone else {
            await delete(session)
            return
        }
        
        //session.alone
        await day.alone ? reset(bubble) : delete(day: day)
    }
    
    //new method
    func delete(runMode:RunMode) async {
        guard
            let session = runMode.session,
            let day = session.day,
            let bubble = day.bubble
        else { return }
        
        runMode.markedForDeletion = true
        
        removeAddNoteButton(for: bubble)
        
        guard runMode.alone else {
            delete(runMode)
            return
        }
        
        guard session.alone else {
            await delete(session)
            return
        }
        
        //runMode.alone, session.alone
        await day.alone ? reset(bubble) : delete(day: day)
    }
    
    func delete(lap:Lap) async {
        guard
            let runMode = lap.runMode,
            let session = runMode.session,
            let day = session.day,
            let bubble = day.bubble
        else { return }
        
        lap.markedForDeletion = true
        
        removeAddNoteButton(for: bubble)
        
        guard lap.alone else {
            updateDurations(lap, runMode, session, bubble)
            
            let sessionID = session.persistentModelID
            updateEvent(.notesAndTitle, for: sessionID)
            
            if runMode.isLatest {
                updateUI(for: bubble)
            }
            
            return
        }
        
        guard runMode.alone else {
            delete(runMode)
            return
        }
        
        guard session.alone else {
            await delete(session)
            return
        }
                
        //lap.alone, runMode.alone, session.alone
        await day.alone ? reset(bubble) : delete(day: day)
    }
    
    //MARK: - Notes
    func deleteNote(_ note:String, for notable:Notable) {
        let context = container.mainContext
        
        if notable as? Bubble != nil {
            let predicate = #Predicate<BubbleNote>{ $0.note == note }
            try? context.delete(model: BubbleNote.self, where: predicate)
        } else if notable as? Lap != nil {
            let predicate = #Predicate<LapNote>{ $0.note == note }
            try? context.delete(model: LapNote.self, where: predicate)
        }
        
        try? context.save()
    }
    
    //MARK: -
    func assignAndCreateNote(enteredText: inout String, to bubble:Bubble) {
        guard !enteredText.isEmpty else { return }
        
        enteredText.removeWhiteSpaceAtBothEnds()
        
        if enteredText.isEmpty { return }
        
        secretary.confirmation(show: .noteCreated)
        
        //create and assign note
        let note = BubbleNote(text: enteredText, bubble: bubble)
        bubble.modelContext?.insert(note)
        bubble.note = enteredText
        
        if let latestSession = bubble.latestSession {
            calManager.updateEvent(.title, for: latestSession)
        }
        
        try? bubble.modelContext?.save()
    }
    
    func assignAndCreateNote(enteredText: inout String, to lap:Lap) {
        guard !enteredText.isEmpty else { return }
        
        let context = container.mainContext
        
        enteredText.removeWhiteSpaceAtBothEnds()
        
        if enteredText.isEmpty { return }
        
        secretary.confirmation(show: .noteCreated)
        
        let bubble = lap.runMode?.session?.day?.bubble
        
        let fakeLap = lap.note == "does not exist yet"
        
        let note = LapNote(
            text: enteredText, lap: fakeLap ? nil : lap, bubble: bubble
        )
        
        context.insert(note)

        if fakeLap {
            bubble?.upnextLapNote = enteredText
        } else {
            lap.note = enteredText
        }
        
        try? context.save()
    }
    
    func userTappedNote(_ note:String, for notable:Notable) {
        UserFeedback.singleHaptic(.medium)
        
        let context = container.mainContext
        
        secretary.confirmation(show: .noteCreated)
                
        if let bubble = notable as? Bubble {
            //if note exists, update date, else create new note
            
            bubble.note = note
            
            let predicate = #Predicate<BubbleNote>{ $0.note == note }
            let descriptor = FetchDescriptor(predicate: predicate)
            
            if let existingBubbleNote = try? context.fetch(descriptor).first {
                existingBubbleNote.date = .now
            } else {
                let note = BubbleNote(text: note, bubble: bubble)
                context.insert(note)
            }
            
            if let latestSession = bubble.latestSession {
                calManager.updateEvent(.title, for: latestSession)
            }
            
        } else if let lap = notable as? Lap {
            let fakeLap = lap.note == "does not exist yet"

            if !fakeLap {
                lap.note = note
            } else {
                lap.runMode?.session?.day?.bubble?.upnextLapNote = note
            }
            
            let predicate = #Predicate<LapNote>{ $0.note == note }
            let descriptor = FetchDescriptor(predicate: predicate)
            
            //update date and reassign bubble
            if let existingLapNote = try? context.fetch(descriptor).first {
                //update date, so that note moves on top of the list
                existingLapNote.date = .now
                
                //reassign bubble
                existingLapNote.bubble = lap.runMode?.session?.day?.bubble
            } else {
                let bubble = notable as? Bubble
                let note = LapNote(text: note, lap: fakeLap ? nil : lap, bubble: bubble)
                context.insert(note)
            }
            
            let sessionID = lap.runMode?.session?.persistentModelID

            let hasCalendar = lap.runMode?.session?.day?.bubble?.hasCalendar ?? false

            //crash if it updates calendar event for a fake lap
            if !fakeLap && hasCalendar {
                delayExecution(.now() + 2) {
                    self.updateEvent(.notesAndTitle, for: sessionID)
                }
            }
        }
                
        if context.hasChanges {
            try? context.save()
        }
    }
            
    func removeNote(for lap:Lap) {
        let context = lap.modelContext
        lap.note = nil
        try? context?.save()
        
        //that counter has calendar, must update event
        if lap.runMode?.session?.hasEvent ?? false {
            let sessionID = lap.runMode!.session!.persistentModelID
            updateEvent(.notesAndTitle, for: sessionID)
        }
    }
            
    func delete(_ recentDuration:RecentDuration) {
        let id = recentDuration.persistentModelID
        
        Task.detached {
            let actor = BackgroundActor(modelContainer: self.container)
            
            await actor.perform { context in
                if let recentDuration = context.model(for: id) as? RecentDuration {
                    context.delete(recentDuration)
                    try? context.save()
                }
            }
        }
    }
    
    func removeAllData() {
        withAnimation {
            secretary.path = []
        }
        
        delayExecution(.now() + 1.0) {
            Task.detached {
                let actor = BackgroundActor(modelContainer: self.container)
                
                await actor.perform { context in
                    try? context.delete(model: Bubble.self)
                    try? context.save()
                }
            }
        }
    }
    
    func change(color: Bubble.Color?, for bubble :Bubble?) {
        guard let id = bubble?.persistentModelID else { return }
        bubble?.color = color ?? .red
        
        Task {//it's mainActor since merthod is @MainActor
            await notificationScheduler.updateColor(for: bubble)
        }
        
        LiveActivityManager.shared.refresh(.colorChange, for: bubble)
        
        Task.detached {
            let actor = BackgroundActor(modelContainer: self.container)
            
            await actor.perform { bContext in
                guard let theBubble = bContext.model(for: id) as? Bubble else { return }
                
                theBubble.color = color ?? .red
                try? bContext.save()
            }
        }
    }
        
    private let minutes = [5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60]
    
    private func repeatTimer(_ timer:Bubble) {
        /*
         create and insert new lap
         reset timer.currentClock ⚠️
         update BubbleCell.display
         add session.duration to archivedDuration ⚠️
         reset session.duration ⚠️
         */
        
        let context = timer.modelContext
        timer.latestRunMode?.isArchived = true
        
        //create and insert new lap
        let newRunMode = RunMode(timer.latestSession)
        let estimatedEnd = timer.startDelay?.estimatedEnd
        
        let newLap = Lap(runMode: newRunMode, estimatedEnd)
        secretary.addNoteButton(.show, lap: newLap)
        
        context?.insert(newLap)
        
        //reset currentClock
        timer.currentClock = timer.initialClock
        
        //update bubbleCell.display
        timer.updater.refresh(.repeatTimer)
        LiveActivityManager.shared.refresh(.start, for: timer)
    }
    
    func pause(_ bubble:Bubble) {
        guard bubble.state == .running else { return }
        
        removeAddNoteButton(for: bubble)
        
        bubble.latestLap?.close()
        
        //update session and runMode durations
        let lapDuration = bubble.latestLap?.duration
        bubble.latestSession?.duration(.increase, by: lapDuration)
        bubble.latestRunMode?.duration(.increase, by: lapDuration)
        
        //update bubble.currentClock
        let isTimer = bubble.isTimer
        let totalDuration = bubble.latestRunMode?.duration ?? 0
        
        bubble.currentClock = isTimer ?
        bubble.initialClock - totalDuration : totalDuration
    }
    
    func toggle(_ bubble:Bubble) {
        let rank = bubble.rank
        let context = bubble.modelContext
                
        switch bubble.state {
            case .brandNew: //start
                bubble.latestSession?.isArchived = true
                bubble.isFirstDay = true
                
                //could be the currentDay or a new Day completely
                let day = day(for: bubble)
                
                let newSession = Session(day: day)
                let newRunMode = RunMode(newSession)
                let newLap = Lap(runMode: newRunMode)
                
                secretary.addNoteButton(.show, lap: newLap)
                
                context?.insert(newLap)
                
            case .paused: //start
                if bubble.latestSession?.isClosed ?? true {
                    let day = day(for: bubble)
                    let newSession = Session(day: day)
                    context?.insert(newSession)
                }
                
                let newLap:Lap
                if bubble.latestRunMode?.isArchived ?? true {
                    let newRunMode = RunMode(bubble.latestSession)
                    newLap = .init(runMode: newRunMode)
                } else {
                    newLap = .init(runMode: bubble.latestRunMode)
                }
                
                if bubble.latestSessionNotUsed {
                    secretary.addNoteButton(.show, lap: newLap)
                }
                
                context?.insert(newLap)
                
            case .running: //pause
                secretary.addNoteButton(.dismiss, lap: nil, animation: nil)
                bubble.latestLap?.close()
                
                //update session and runMode durations
                let lapDuration = bubble.latestLap?.duration
                bubble.latestSession?.duration(.increase, by: lapDuration)
                bubble.latestRunMode?.duration(.increase, by: lapDuration)
                
                //update bubble.currentClock
                let isTimer = bubble.isTimer
                let totalDuration = bubble.latestRunMode?.duration ?? 0
                
                //update currentClock
                bubble.currentClock = isTimer ?
                bubble.initialClock - totalDuration : totalDuration
                
            case .timerIsDone, .timerIsDoneBeforeAppLaunch: //start. repeat timer
                repeatTimer(bubble)
        }
        
        bubble.removeStartDelay() 
        
        try? context?.save()
                
        //⚠️ context saved
        delayExecution(.now() + 0.03) {
            if let latestSession = bubble.latestSession {
                self.calManager.updateEvent(.title, for: latestSession)
            }
            
            let moment: BannerMoment = bubble.isRunning ? .start : .pause
            LiveActivityManager.shared.refresh(moment, for: bubble)
            
            Task {
                //initial state. don't set rank if user wants to pause bubble
                await self.notificationScheduler.handleToggle(bubble)
            }
            
            if bubble.isRunning {
                Task {
                    self.setBannerRank(.value(rank))
                }
            }
        }
    } //⚠️2
    
    func closeSession(of bubble:Bubble) {
        UserFeedback.singleHaptic(.heavy)
        
        let rank = bubble.rank
        
        removeAddNoteButton(for: bubble)
        
        guard bubble.state != .brandNew else {
            secretary.confirmation(show: .emptyCounter)
            return
        }
        
        //make sure latestSession is open
        let latestSession = bubble.latestSession
        let isClosed = latestSession?.isClosed ?? false
        
        guard
            let latestSession, !isClosed else {
            secretary.confirmation(show: .sessionClosed)
            return
        }
        
        //animate from open to closed
        let content = bubble.hasCalendar ? .event : CircleConfirmationLabel.Content.sessionClosing
        secretary.confirmation(show: content)
        
        withAnimation {
            latestSession.isExpanded = false
        }
        
        bubble.updater.refresh(.reset)
        
        //reset grandTotal and currentClock
        bubble.currentClock = bubble.initialClock
        
        //close lap if not closed already
        if bubble.latestLap?.pause == nil {
            bubble.latestLap?.close()
            
            //update durations
            let latestLpDuration = bubble.latestLap?.duration ?? 0
            
            bubble.latestSession?.duration += latestLpDuration
            bubble.latestRunMode?.duration += latestLpDuration
        }
        
        latestSession.closeDate = .now
        
        try? bubble.modelContext?.save()
        
        Task.detached {
            await self.notificationScheduler.cancel(for: rank)
            await self.checkSessionsToMove()
        }
        
        //create event or replacePlaceholder with event
        if bubble.hasCalendar || bubble.latestSessionHasEvent {
            let sessionID = latestSession.persistentModelID
            createEvent(for: sessionID)
        }
        
        delayExecution(.now() + 0.5) {
            LiveActivityManager.shared.refresh(.closeSession, for: bubble)
        }
    }

    //⚠️ missing context.save here caused a bug when deleting startDelay
    func reset(_ bubble:Bubble?) async {
        guard let bubble else { return }

        bubble.markAllDaysForDeletion()
        bubble.days?.forEach {
            $0.sessions?.forEach {
                $0.markedForDeletion = true
            }
        } //⚠️ crash on reset

        /*
         cancel notification
         update bubbleCell.display
         reset bubble.currentClock
         delete all sessions
         */
        
        UserFeedback.singleHaptic(.light)

        removeAddNoteButton(for: bubble)
        removePlaceholderEvent(for: bubble)
        bubble.updater.refresh(.reset)
        
        guard bubble.state != .brandNew else { return }
        
        let rank = bubble.rank
        let id = bubble.persistentModelID
        
        //⚠️ potential crash if backgroundQueue (Task.detached) is used
        let task = Task {
            await self.notificationScheduler.cancel(for: rank)
            
            let actor = BackgroundActor(modelContainer: self.container)
            await actor.resetBubble(id)
        }
        
        let _ = await task.value

        delayExecution(.now() + 0.5) {
            LiveActivityManager.shared.refresh(.reset, for: bubble)
        }
    }
    
    ///used with Siri intent
    func startSiri(_ id:ID?) {
        guard let id else { return }
        
        let context = container.mainContext
        guard let bubble = context.model(for: id) as? Bubble else { return }
        bubble.note = "Siri"

        //UI update
        bubble.updater.toggle()
        LiveActivityManager.shared.refresh(.start, for: bubble)

        let day = day(for: bubble)
        let newSession = Session(day: day)
        
        let newRunMode = RunMode(newSession)
        
        let newLap = Lap(runMode: newRunMode)
        
        context.insert(newLap)
        
        do {
            try context.save()
            
            //⚠️ fi
            delayExecution(.now() + 0.03) {
                self.setBannerRank(.value(bubble.rank)) //set banner first
                
                //timers only, notifications
                guard bubble.isTimer else { return }
                
                let mirror = Mirror(
                    bubble.rank,
                    bubble.color,
                    bubble.note,
                    bubble.initialClock,
                    bubble.currentClock
                )
                
                Task.detached {
                    await self.notificationScheduler.setNotification(for: mirror)
                }
            }
        } catch  {
            print("error at start")
        }
    } //⚠️2
    
    private var bubbleCount:Int {
        let context = container.mainContext
        
        return (try? context.fetchCount(FetchDescriptor<Bubble>())) ?? 0
    }
    
    //MARK: - Recent Duration
    func saveRecentDuration(_ value:TimeInterval) {
        Task.detached {
            let actor = BackgroundActor(modelContainer: self.container)
            
            await actor.perform { context in
                let recent = RecentDuration(value: value)
                context.insert(recent)
                try? context.save()
            }
        }
    }
    
    func removeAllRecentDurations() {
        Task.detached {
            let actor = BackgroundActor(modelContainer: self.container)
            
            await actor.perform { context in
                try? context.delete(model: RecentDuration.self)
                try? context.save()
            }
        }
    }
    
    func move(_ session:Session, to target:Bubble?) {
        guard let target else { return }
        
        if session.isClosed && target.receivesSessions {
            
            if secretary.path.isEmpty {
                secretary.confirmation(show: .sessionMoved)
            }
            
            let sessionID = session.persistentModelID
            let targetBubbleID = target.persistentModelID
            
            Task.detached {
                let actor = BackgroundActor(modelContainer: self.container)
                await actor.move(sessionID, to: targetBubbleID)
            }
        } else {
            let source = session.day?.bubble
            
            let sessionMove = SessionMove(
                .willMove, for: session, from: source, to: target
            )
            session.moveStatus = .willMove
            
            session.modelContext?.insert(sessionMove)
            try? session.modelContext?.save()
        }
    }
    
    private func checkSessionsToMove() async {
        let actor = BackgroundActor(modelContainer: container)
        await actor.checkSessionsToMove()
    }
    
    enum DetailedBubbleState {
        case none
        case runningTimer(elapsed:TimeInterval)
        case overdueTimer(overspill:TimeInterval)
    }
    
    func kill(_ id:ID?) -> Bool {
        guard let id else { return false }
        
        let context = container.mainContext
        
        guard
            let timer = context.model(for: id) as? Bubble, timer.latestLap?.pause == nil else { return false }
        
        //delta is time elapsed between lastStart and endDate
        let currentRunModeDuration = timer.latestRunMode?.duration ?? 0.0
        let delta = timer.initialClock - currentRunModeDuration
        
        let currentLap = timer.latestLap
        let endDate = currentLap?.start.addingTimeInterval(delta)
        
        currentLap?.close(endDate)
        timer.latestRunMode?.timerKilled = true
        
        //update durations
        let lapDuration = currentLap?.duration
        timer.latestSession?.duration(.increase, by: lapDuration)
        timer.latestRunMode?.duration(.increase, by: lapDuration)
        
        //changes bubble.state to killed
        timer.currentClock = 0
        
        do {
            try context.save()
            LiveActivityManager.shared.refresh(.killTimer, for: timer)
            return true
        } catch {
            return false
        }
    }
    
    //MARK: -
    nonisolated
    func shouldCancelNotification(for session:Session?) {
        guard let session else { return }
        
        if session == session.day?.bubble?.latestSession {
            let rank = session.day?.bubble?.rank
            
            Task {
                await self.notificationScheduler.cancel(for: rank)
            }
            
            session.day?.bubble?.updater.refresh(.reset)
        }
    }
    
    //MARK: - Init
    static let shared = ViewModel()
    
    var task:Task<(), Never>?
    
    private init() {
        observe_ToggleBubbleIntent()
        observe_StartCounterIntent()
    }
}

extension ViewModel {
    @MainActor
    class Preview {
        static let bubble:Bubble = {
            let bubble = Bubble(.timer(1000), .red)
            return bubble
        }()
    }
}

//Live Activity
extension ViewModel {
    private func observe_ToggleBubbleIntent() {
        let center = NotificationCenter.default
        let notifications = center.notifications(named: .toggleBubbleLiveActivity)
        
        task = Task {
            for await notification in notifications {
                if notification.name == .toggleBubbleLiveActivity {
                    guard let rank = UserDefaults.shared.value(forKey: "bannerRank") as? Int else { return }
                    
                    let context = self.container.mainContext
                    let predicate = #Predicate<Bubble> { $0.rank == rank }
                    let descriptor = FetchDescriptor(predicate: predicate)
                    
                    guard
                        let bubble = try? context.fetch(descriptor).first
                    else { return }
                    
                    self.toggle(bubble)
                    bubble.updater.toggle()
                }
            }
        }
    }

    private func observe_StartCounterIntent() {
        let center = NotificationCenter.default
        let notifications = center.notifications(named: .startCounter)

        task = Task {
            for await notification in notifications {
                if notification.name == .startCounter {
                    let seconds = notification.userInfo!["startCounter"] as! TimeInterval
                    let kind = seconds == 0 ? Bubble.Kind.stopwatch : .timer(seconds)
                    let id = await createBubble(kind, color: .siri)
                    startSiri(id)
                }
            }
        }
    }

    func bubble(with rank:Int?) -> Bubble? {
        guard let rank else { return nil }
        
        let actor = BackgroundActor(modelContainer: container)
        
        let context = actor.modelExecutor.modelContext
        let predicate = #Predicate<Bubble> { $0.rank == rank }
        let descriptor = FetchDescriptor(predicate: predicate)
        return try? context.fetch(descriptor).first
    }
}

//StartDelay
extension ViewModel {
    func save(startDelay:TimeInterval, for bubble:Bubble) {
        bubble.startDelay = .init(
            duration: startDelay,
            bubble: bubble
        )
        
        try? bubble.modelContext?.save()
        LiveActivityManager.shared.refresh(.startDelay, for: bubble)
    }
    
    func sdButtonToggle(_ startDelay:StartDelay) {
        let viewContext = container.mainContext
        guard let bubble = startDelay.bubble else { return }
        
        switch startDelay.state {
            case .brandNew:
                let newlap = StartDelayLap(startDelay)
                viewContext.insert(newlap)
                
            case .paused:
                let newlap = StartDelayLap(startDelay)
                viewContext.insert(newlap)
                
            case .running(remaining: _):
                startDelay.latestLap?.close()
                let lapDuration = startDelay.latestLap?.duration ?? 0.0
                startDelay.currentClock -= lapDuration
                
            case .overrunning(overspill: _):
                break
        }
        
        Task {
            await notificationScheduler.handleToggleSD(bubble)
        }
        
        try? viewContext.save()
    } //1
    
    func start(_ bubble:Bubble?) {
        guard
            let bubble,
            let context = bubble.modelContext else { return }
        
        let estimatedStart = bubble.startDelay?.estimatedEnd
        
        switch bubble.state {
            case .brandNew:
                bubble.latestSession?.isArchived = true
                    
                let day = day(for: bubble)
                let newSession = Session(day: day)
                
                let newRunMode = RunMode(newSession)
                
                let newlap = Lap(runMode: newRunMode, estimatedStart)
                
                secretary.addNoteButton(.show, lap: newlap)
                
                context.insert(newlap)
                
            case .paused:
                if bubble.latestSession?.isClosed ?? false {
                    let day = day(for: bubble)
                    let newSession = Session(day: day)
                    context.insert(newSession)
                }
                
                let newLap:Lap
                
                if bubble.latestRunMode?.isArchived ?? true {
                    let newRunMode = RunMode(bubble.latestSession)
                    newLap = .init(runMode: newRunMode, estimatedStart)
                } else {
                    newLap = .init(runMode: bubble.latestRunMode, estimatedStart)
                }
                
                context.insert(newLap)
                
            case .timerIsDone:
                repeatTimer(bubble)
                
            default:
                return
        }
        
        bubble.updater.start() //UI
        
        setBannerRank(.value(bubble.rank))
        LiveActivityManager.shared.refresh(.start, for: bubble)
        
        bubble.removeStartDelay() //⚠️ remove here, and NOT before switch
        
        try? context.save()
    } //2
}

extension ViewModel {
    typealias KillState =  BackgroundActor.KillState
    
    //only running bubbles need to update
    func willEnterForeground(_ bubble:Bubble) {
        guard bubble.isRunning else { return }
        
        let id = bubble.persistentModelID
        
        //only timers have 'totalRemaining' set
        let totalRemaining = bubble.totalRemaining
        
        var killTimer = false
        
        if let totalRemaining, totalRemaining <= 0 {
            killTimer = kill(id)
        }
                        
        bubble.updater.refresh(killTimer ? .timerKilled : .runningSnapshot)
    }
    
    func willAppear(_ bubble:Bubble) async {
        //make sure it's called only once per counter
        guard secretary.detailViewHidden else { return }
        
        let bubbleID = bubble.persistentModelID
        
        let task = Task.detached { () -> (Bubble.ExpectedState, StartDelay.State?) in
            let actor = BackgroundActor(modelContainer: self.container)
            let expectedState = await actor.handleExpectedState(bubbleID)
            
            return expectedState
        }
        
        let tupple = await task.value
        
        let killTimer = tupple.0.state == .timerIsDone ||
        tupple.0.state == .timerIsDoneBeforeAppLaunch
        
        bubble.startDelay?.updater?.setup(tupple.1)
        
        if killTimer {
            //ViewModel killed timer
            bubble.updater.refresh(.timerKilled)
            LiveActivityManager.shared.refresh(.killTimer, for: bubble)
        } else {
            bubble.updater.setup(tupple.0)
        }
    }
}

extension ViewModel {
    nonisolated
    func createPlaceholder(for sessionID:ID) async -> String? {
        Task {
            await secretary.confirmation(show: .placeholderEvent)
        }
        
        let task = Task.detached { () -> String? in
            let permited = await self.calManager.requestUserPermission()
            
            if permited {
                let actor = BackgroundActor(modelContainer: self.container)
                let eventID = await actor.createPlaceholder(for: sessionID)
                return eventID
            }
            
            return nil
        }
        
        let result = await task.value
        return result
    }
    
    func createEvent(for sessionID:ID) {
        secretary.confirmation(show: .event)
        
        Task.detached {
            let userAllows = await self.calManager.requestUserPermission()
            
            if userAllows {
                let actor = BackgroundActor(modelContainer: self.container)
                await actor.createEvent(for: sessionID)
            }
        }
    }
    
    func updateEvent(_ reason:CalManager.RefreshReason, for sessionID:ID?) {
        guard let sessionID else { return }
        
        Task.detached {
            let permited = await self.calManager.requestUserPermission()
            
            if permited {
                let actor = BackgroundActor(modelContainer: self.container)
                await actor.updateEvent(reason, for: sessionID)
            }
        }
    }
    
    func removeEvent(for sessionID:ID) {
        secretary.confirmation(show: .eventRemoved)
        
        Task.detached {
            let actor = BackgroundActor(modelContainer: self.container)
            await actor.removeEvent(for: sessionID)
        }
    }
    
    ///remove placeholder if it has one. final events are not removed
    private func removePlaceholderEvent(for bubble:Bubble) {
        guard let latestSession = bubble.latestSession
        else { return }
        
        guard latestSession.hasPlaceholderEvent else { return }
        
        let sessionID = latestSession.persistentModelID
        removeEvent(for: sessionID)
    }
}

//Live Activity
extension ViewModel {
    func setBannerRank(_ operation:Operation) {
        switch operation {
            case .value(let rank):
                guard let rank else { return }
                guard Secretary.bannerRank != rank else { return }
                
                UserDefaults.shared.setValue(rank, forKey: "bannerRank")
                
                //notify
                center.post(.bannerRankChanged)
                Secretary.bannerRank = rank
                
            case .reset(_):
                if let rank = UserDefaults.shared.value(forKey: "bannerRank") as? Int, rank == rank {
                    UserDefaults.shared.setValue(nil, forKey: "bannerRank")
                    
                    //notify
                    center.post(.bannerRankChanged)
                    Secretary.bannerRank = nil
                }
        }
    }
    
    enum Operation {
        case value(Int?)
        case reset(Int?)
    }
}

extension ViewModel {
    private func updateDurations(
        _ lap: Lap,
        _ runMode: RunMode,
        _ session: Session,
        _ bubble: Bubble) {
            
            //update durations: SS, Session, bubble.currentClock
            let lapDuration = lap.duration
            runMode.duration(.decrease, by: lapDuration)
            session.duration(.decrease, by: lapDuration)
            
            bubble.currentClock = bubble.isTimer ?
            bubble.initialClock - runMode.duration : runMode.duration
            
            //delete lap
            let context = container.mainContext
            context.delete(lap)
            try? context.save()
        }
    
    func updateUI(for bubble:Bubble) {
        if !bubble.isRunning {
            bubble.updater.refresh(.isNotRunning)
        }
        
        LiveActivityManager.shared.refresh(bubble.isRunning ? .start : .pause, for: bubble)
        
    }
    
    private func delete(_ runMode:RunMode) {
        let id = runMode.persistentModelID
        runMode.markedForDeletion = true
        
        UserFeedback.singleHaptic(.medium)
        let isLatestRunMode = runMode.isLatest
        
       let updateUI = isLatestRunMode && (runMode.session?.isLatest ?? false)
        
        Task.detached {
            let actor = BackgroundActor(modelContainer: self.container)
            
            await actor.perform { context in
                guard
                    let runMode = context.model(for: id) as? RunMode,
                    let bubble = runMode.session?.day?.bubble
                else { return }
                                
                //if session has only one ss, and day has only one session and bubble has only one day
                let session = runMode.session
                
                session?.duration(.decrease, by: runMode.duration)
                
                bubble.currentClock = bubble.isTimer ?
                bubble.initialClock - runMode.duration : runMode.duration
                
                session?.delete(runMode)
                
                if runMode.isLatest {
                    //reset bubble
                    session?.day?.bubble?.resetCurrentClock()
                }
                
                if session?.runModeCount == 0 {
                    let day = session?.day
                    day?.delete(.one(session))
                    
                    if day?.sessionCount == 0 {
                        let bubble = day?.bubble
                        bubble?.delete(.one(day))
                        //reset display and live activity
                        
                        if bubble?.dayCount == 0 {
                            //reset bubble
                        }
                    }
                }
                try? context.save()
            }
        }
        
        //update bubble.display and liveActivity if latest runMode was deleted
        if updateUI {
            delayExecution(.now() + 0.2) {
                let bubble = runMode.session?.day?.bubble
                
                bubble?.updater.refresh(.reset)
                LiveActivityManager.shared.refresh(.reset, for: bubble)
            }
        }
    }
    
    private func delete(_ session:Session) async {
        guard let bubble = session.day?.bubble else { return }
        
        let shouldReset = bubble.hasOnlyOneSession
        
        if shouldReset {
            await reset(bubble)
            return
        }
        
        let isLatestSession = session.isLatest
        
        let context = session.modelContext
        context?.delete(session)
        
        calManager.removeEvent(for: session)
        
        try? context?.save()
        
        if isLatestSession {
            delayExecution(.now() + 0.03) {
                LiveActivityManager.shared.refresh(.reset, for: bubble)
                bubble.updater.refresh(.reset)
            }
        }
    }
    
    private func removeAddNoteButton(for bubble:Bubble?) {
        //hide for bubble reset, close session, delete lap, runMode, session, day, bubble
        let lap = secretary.addNoteButton
        let hide = lap?.runMode?.session?.day?.bubble == bubble
        if hide {
            secretary.addNoteButton(.dismiss, lap: nil, animation: nil)
        }
    }
}
