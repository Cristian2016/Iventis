//
//  ViewModel.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//1 do not use container as computed property. Container created each time ModelActor.init()
//2 bubble and theBubble must be refreshed! It's a shitshow

import Foundation
import Observation
import SwiftData
import MyPackage
import SwiftUI

@Observable
final class ViewModel:Sendable {
    let secretary = Secretary()
            
    //1 ⚠️ Wrong!
    let container: ModelContainer = {
        let schema = Schema([Bubble.self, RecentDuration.self])
        
        let configuration =
        ModelConfiguration(schema: schema,
                           groupContainer: .identifier(.appGroupName),
                           cloudKitDatabase: .automatic)
        
        do {
            print("ModelContainer created")
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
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
                    print("signalTimer start")
                    signalTimer.perform(.start)
                }
            case .pause:
                if signalTimerRuns {
                    print("signalTimer pause")
                    signalTimer.perform(.pause)
                }
        }
    }
    
    //MARK: - Model manipulation
    @MainActor
    func create(_ kind:Bubble.Kind, color: Bubble.Color) async -> PersistentIdentifier? {
        
        let bubble = Bubble(kind, color)
        container.mainContext.insert(bubble)
        
        do {
            try container.mainContext.save()
            return bubble.persistentModelID
        } catch {
            return nil
        }
    }
    
    @MainActor
    func delete(_ bubble:Bubble) {
        Task {
          await LocalNotifications.shared.cancelNotification(for: bubble)
        }
        
        bubble.markedForDeletion = true
        
        if !secretary.path.isEmpty {
            withAnimation { secretary.path = [] }
        }  
        
        bubble.updater.stopObserve()
        
        let context = bubble.modelContext
        context?.delete(bubble)
        try? context?.save()
    }
    
    //MARK: -    
    func delete(_ session:Session) {
        UserFeedback.singleHaptic(.light)
        let id = session.persistentModelID
        
        if session == session.bubble?.latestSession {
            session.bubble?.updater.refreshForReset()
        }
        
        Task {
            let actor = BackgroundActor(modelContainer: container)
            
            await actor.perform { context in
                let theSession = context.model(for: id) as? Session
                
                theSession?.bubble?.grandTotal = theSession?.bubble?.initialClock ?? 0
                                
                context.tryDelete(theSession)
                try? context.save()
            }
        }
    }
    
    @MainActor
    func deleteLap(_ lap:Lap) async {
        let id = lap.persistentModelID
                
        //if latest lap, reset counter display
        if lap == lap.session?.bubble?.latestLap {
            lap.session?.bubble?.updater.refreshForReset()
        }
        
        let task = Task.detached {
            let actor = BackgroundActor(modelContainer: self.container)
            
            await actor.perform { context in
                let theLap = context.model(for: id) as? Lap
                
                let laps = theLap?.session?.laps
                let session = theLap?.session
                
                if laps?.count == 1 {
                    context.tryDelete(theLap)
                    context.tryDelete(session)
                } else {
                    //update session.totalDurtation
                    session?.totalDuration -= (theLap?.duration ?? 0)
                    
                    //update currentClock as well
                    if let theBubble = theLap?.session?.bubble {
                        let totalDuration = theBubble.latestSession?.totalDuration ?? 0
                        
                        theBubble.currentClock = theBubble.isTimer ? theBubble.grandTotal - totalDuration : totalDuration
                    }
                    
                    context.tryDelete(theLap) //delete lap
                }
                
                try? context.save()
            }
        }
        
        let _ = await task.value //make sure task complete
        
        //refresh session, if any
        guard let sessionID = lap.session?.persistentModelID else { return }
        
        lap.session?.bubble?.updater.refresh()
                
        NotificationCenter.default.post(name: .refreshSession, object: nil, userInfo: ["session" : sessionID])
    }
                
    func removeAllData() {
        Task {
            let actor = BackgroundActor(modelContainer: container)
            
            await actor.perform { context in
                try? context.delete(model: Bubble.self)
                context.trySave()
            }
        }
    }
    
    func change(color: Bubble.Color?, for bubble :Bubble?) {
        guard let id = bubble?.persistentModelID else { return }
        bubble?.color = color ?? .red
        
        Task {
            let actor = BackgroundActor(modelContainer: container)
            
            await actor.perform { context in
                let theBubble = context.model(for: id) as? Bubble
                theBubble?.color = color ?? .red
                context.trySave()
            }
        }
    }
    
    func fetchSessions(for bubbleID:PersistentIdentifier) async -> [Session] {
        return []
    }
    
    private let minutes = [5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60]
    
    func setStartDelay(of bubble:Bubble?, by amount:TimeInterval) {
        guard let bubble else { return }
        let id = bubble.persistentModelID
        
        Task {
            let actor = BackgroundActor(modelContainer: container)
            
            await actor.perform { context in
                let theBubble = context.model(for: id) as? Bubble
                theBubble?.startDelay = amount
                context.trySave()
            }
        }
    }
    
    ///used to express an error when saving  SwiftData context
    enum ToggleError:Error {
        case contextSavingError
    }
    
    @MainActor
    func toggle(_ bubble:Bubble) {
        let context = container.mainContext
        
        Task {
            await LocalNotifications.shared.handleNotification(for: bubble)
        }
        
        switch bubble.state {
            case .brandNew:
                let newSession = Session(bubble: bubble)
                
                let newlap = Lap(session: newSession)
                context.insert(newlap)
                
            case .paused:
                if bubble.latestSession?.isClosed ?? false {
                    let newSession = Session(bubble: bubble)
                    context.insert(newSession)
                }
                
                let newlap = Lap(session: bubble.latestSession)
                context.insert(newlap)
                
            case .running:
                bubble.latestLap?.close()
                
                //update session.duration
                bubble.latestSession?.totalDuration +=
                bubble.latestLap?.duration ?? 0
                
                //update bubble.currentClock
                let isTimer = bubble.isTimer
                let totalDuration = bubble.latestSession?.totalDuration ?? 0
                
                bubble.currentClock = isTimer ? bubble.grandTotal - totalDuration : totalDuration
                
            case .killed: //repeat timer
                let newlap = Lap(session: bubble.latestSession) //create lap
                context.insert(newlap)
                
                bubble.grandTotal += bubble.initialClock
                bubble.currentClock = bubble.initialClock //reset currentClock
                
                bubble.updater.refreshForTimerRepeat()
        }
        
        try? context.save()
    } //⚠️2
    
    @MainActor
    func closeSession(of bubble:Bubble) {
        UserFeedback.singleHaptic(.heavy)
        
        guard bubble.state != .brandNew else { return }
        
        guard let latestSession = bubble.latestSession, !latestSession.isClosed else { return }
        
        bubble.updater.refreshForReset()
        
        //reset grandTotal and currentClock
        bubble.grandTotal = bubble.initialClock
        bubble.currentClock = bubble.initialClock
        
        //close lap if not closed already
        if bubble.latestLap?.pause == nil {
            bubble.latestLap?.close()
            
            bubble.latestSession?.totalDuration +=
            bubble.latestLap?.duration ?? 0
        }
        
        latestSession.isClosed =  true
        
        try? bubble.modelContext?.save()
        
        print(#function, " session can be closed")
    }
    
    func reset(_ bubble:Bubble) {
        if
            bubble.state == .brandNew,
            bubble.sessions.isEmpty { return }
        
        let id = bubble.persistentModelID
        UserFeedback.singleHaptic(.light)
        
        bubble.updater.refreshForReset()
        
        Task {
            let actor = BackgroundActor(modelContainer: container)
            
            await actor.perform { context in
                guard let theBubble = context.model(for: id) as? Bubble else { return }
                
                theBubble.currentClock = theBubble.initialClock
                
                theBubble.sessions.forEach { context.delete($0) }
                
                theBubble.grandTotal = theBubble.initialClock
                
                try? context.save()
            }
        }
    }
    
    ///used with Siri intent
    @MainActor
    func start(_ id:PersistentIdentifier?) {
        guard let id else { return }
        
        let context = container.mainContext
        let bubble = context.model(for: id) as? Bubble
        bubble?.name = "Siri"
        
        let newSession = Session(bubble: bubble)
        let newlap = Lap(session: newSession)
        
        context.insert(newlap)
        
        do {
            try context.save()
            bubble?.updater.toggle() //UI update
            
            Task {
                await LocalNotifications.shared.setNotification(for: bubble)
            }
        } catch  {
            print("error at start")
        }
    } //⚠️2
    
    //MARK: - Recent Duration
    func saveRecentDuration(_ value:TimeInterval) {
        Task {
            let actor = BackgroundActor(modelContainer: container)
            
            await actor.perform { context in
                let recent = RecentDuration(value: value)
                context.insert(recent)
                context.trySave()
            }
        }
    }
    
    func removeAllRecentDurations() {
        Task {
            let actor = BackgroundActor(modelContainer: container)
            
            await actor.perform { context in
                try? context.delete(model: RecentDuration.self)
                context.trySave()
            }
        }
    }
    
    func delete(_ recentDuration:RecentDuration) {
        let id = recentDuration.persistentModelID
        
        Task {
            let actor = BackgroundActor(modelContainer: container)
            
            await actor.perform { context in
                let obj = context.model(for: id)
                context.delete(obj)
                context.trySave()
            }
        }
    }
    
    func changeInitialClock(of bubble:Bubble, to value:TimeInterval) {
        bubble.initialClock = value
    }
        
    ///if timer is overdue, this method will return an adjusted lap.pause date. ex: (true, date) or (false, nil)
    @MainActor
    func isOverdue(_ bubble:Bubble) async -> (Bool, Date?) {
        //starts off on mainQueue
        guard
            bubble.isTimer, bubble.isRunning
        else { return (false, nil) }
        
        var shouldKill = false
        var overspill = TimeInterval(0)
        var computedLapCloseDate:Date?
                
        let start = bubble.latestLap?.start ?? .now
        let grandTotal = bubble.grandTotal
        let totalDuration = bubble.latestSession!.totalDuration
        
        //task runs on bQueue
        let value = Task.detached {
            let elapsedSinceLastStart = Date.now.timeIntervalSince(start)
            let totalElapsed = totalDuration + elapsedSinceLastStart
            
            overspill = grandTotal - totalElapsed
                                    
            shouldKill = overspill <= 0 ? true : false
        }
        
        //back to mainQueue
        let _ = await value.result //task finished execution
        
        computedLapCloseDate =  Date().addingTimeInterval(overspill)
        
        return (shouldKill, computedLapCloseDate)
    }
        
    @MainActor
    func killTimer(_ bubble:Bubble?, at date:Date? = nil) async {
        guard bubble?.latestLap?.pause == nil else { return }
        
        bubble?.latestLap?.close(date)
        
        bubble?.latestSession?.totalDuration +=
        bubble?.latestLap?.duration ?? 0
        
        //changes bubble.state to killed
        bubble?.currentClock = 0
        
        try? bubble?.modelContext?.save()
    }
    
    //MARK: - Init
    static let shared = ViewModel()
    private init() { }
}

@ModelActor
final actor BackgroundActor {
    func perform(closure: @escaping (ModelContext) -> ()) {
        closure(modelContext)
    }
}

final actor MyActor: ModelActor {
    let modelContainer: ModelContainer
    
    let modelExecutor: any ModelExecutor
    
    let context:ModelContext
    
    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.context = ModelContext(modelContainer)
        self.modelExecutor = DefaultSerialModelExecutor(modelContext: context)
    }
    
    //MARK: -
    func load<T:PersistentModel>() -> [T] {
        let descriptor = FetchDescriptor<T>()
        let result = try?  modelContext.fetch(descriptor)
        return result ?? []
    }
}

final actor BActor:ModelActor {
    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor
    
    init(_ container:ModelContainer) {
        self.modelContainer = container
        let bContext = ModelContext(container)
        self.modelExecutor = DefaultSerialModelExecutor(modelContext: bContext)
    }
    
    func perform(closure: (ModelContext) -> ()) {
        closure(modelContext)
    }
}
