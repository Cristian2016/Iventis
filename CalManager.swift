//
//  CalManager.swift
//  EZ
//
//  Created by Cristian Lapusan on 13.03.2025.
// case fullAccess: read and write access
// case writeOnly: write-only access
// case denied: user has denied access
// case notDetermined: user hasn’t chosen yet
// case restricted: app isn’t authorized to access the service.

import Foundation
import EventKit
import SwiftUI
import MyPackage
import EventKitUI


//MARK: - Public API
extension CalManager {
    func requestUserPermission() async -> Bool {
        guard !userAllows else {
            return true
        }
        
        do {
            let success = try await eventStore.requestFullAccessToEvents()

            if success {
                UserDefaults.shared.set(true, forKey: "calPermissionRequested")
                return true
            } else {
                return false
            }
            
        } catch let error {
            print("requestFullAccessToEvents failed \(error.localizedDescription)")
            return false
        }
    }
    
    func eventURL(for session:Session) -> URL? {
        guard
            let eventID = session.strippedEventID,
            let event = eventStore.event(withIdentifier: eventID)
        else { return nil }
        
        let urlString = eventURL(for: event)
        return URL(string: urlString)
    }
    
    func createPlaceholder(for session:Session) -> String? {
        guard session.eventIdentifier == nil else {
            return nil
        }
        
        let matchingCalendar = self.matchingCalendar(for: session)

        let event = EKEvent(eventStore: eventStore)
        event.calendar = matchingCalendar
        event.title = "⚠️ " + eventTitle(for: session)
        event.startDate = session.firstRunMode?.firstLap?.start ?? .now
        event.endDate = event.startDate.addingTimeInterval(1800)
        event.alarms = nil
        event.notes = """
        ⚠️ This is an event placeholder. 
        Long tap the counter to create the actual event.
        """
        
        do {
            try eventStore.save(event, span: .thisEvent, commit: true)
            
            //set session properties
            session.eventIdentifier = event.eventIdentifier + "placeholder" //23
                        
            try? session.modelContext?.save()
            return session.eventIdentifier
        } catch let error {
            print("*createEvent error \(error.localizedDescription)")
            return nil
        }
    }
    
    //replaces placeholder event with the actual event, when user closes session
    func replacePlaceholder(for session:Session) {
        guard
            let eventID = session.strippedEventID,
            let placeholder = eventStore.event(withIdentifier: eventID)
        else { return }
        
        session.eventIdentifier = eventID
        
        placeholder.title = eventTitle(for: session)
        placeholder.endDate = session.latestRunMode?.latestLap?.pause ?? .now
        placeholder.notes = (session.eventNotes ?? "") + noteSupplement
        
        do {
            try eventStore.save(placeholder, span: .thisEvent, commit: true)
            
            session.eventIdentifier = placeholder.eventIdentifier
            
            try? session.modelContext?.save()
        } catch let error {
            print("*createEvent error \(error.localizedDescription)")
        }
    }

    func createEvent(for session:Session) {
        if session.hasEvent {
            replacePlaceholder(for: session)
            return
        }

        let matchingCalendar = self.matchingCalendar(for: session)

        let event = EKEvent(eventStore: eventStore)
        event.calendar = matchingCalendar
        event.title = eventTitle(for: session)
        event.startDate = session.firstRunMode?.firstLap?.start ?? .now
        event.endDate = session.latestRunMode?.latestLap?.pause ?? .now
        event.alarms = nil
        event.notes = (session.eventNotes ?? "") + noteSupplement
        
        do {
            try eventStore.save(event, span: .thisEvent, commit: true)
            session.eventIdentifier = event.eventIdentifier
            try? session.modelContext?.save()
        } catch let error {
            print("*createEvent error \(error.localizedDescription)")
        }
    }
    
    func updateEvent(_ reason:RefreshReason, for session:Session) {
        //strip eventID removes 'placeholder' suffix from eventIdentidier
        guard
            let id = session.strippedEventID,
            let event = eventStore.event(withIdentifier: id) else {  return }
                
        switch reason {
            case .title:
                event.title = eventTitle(for: session)
                
            case .notesAndTitle:
                event.title = eventTitle(for: session)
                
                let userCalNotes = userCalNotes(for: event.notes)
                event.notes = (session.eventNotes ?? "") + userCalNotes
        }
        
        try? self.eventStore.save(event, span: .thisEvent, commit: true)
    }
    
    func removeEvent(for session:Session) {
        guard
            let eventID = session.strippedEventID,
            let event = eventStore.event(withIdentifier: eventID)
        else {
            //maybe user has deleted event in the calandar App. Make sure to reflect dat in EZ app
            session.eventIdentifier = nil
            try? session.modelContext?.save()
            return
        }
        
        do {
            try eventStore.remove(event, span: .thisEvent)
            session.eventIdentifier = nil
            try? session.modelContext?.save()
        } catch let error {
            print("error \(error.localizedDescription)")
        }
    }
}

extension CalManager {
    var allCalendars:Set<EKCalendar> {
        let calDAV = eventStore.sources.filter { $0.sourceType == .calDAV }.first
        return calDAV?.calendars(for: .event) ?? .init()
    }

    //on my phone is 'Inbox 📥'
    var defaultCalendar:EKCalendar? {
        //sourceType .calDav
        cal(for: defaultCalendarID) ?? eventStore.defaultCalendarForNewEvents
    }

    //iCloud stored
    var defaultCalendarID:String? {
        get {
            let store = NSUbiquitousKeyValueStore.default
            return store.string(forKey: .Key.defaultCalendar)
        }

        set {
            let store = NSUbiquitousKeyValueStore.default
            store.set(newValue, forKey: .Key.defaultCalendar)
        }
    }

    //priority bubble.matchingCalendar, else returns default calendar
    private func matchingCalendar(for session:Session) -> EKCalendar? {
        cal(for: session.day?.bubble?.matchingCalID) ?? defaultCalendar
    }
}

//runs background thread only
final class CalManager: @unchecked Sendable {
    private func eventURL(for event: EKEvent) -> String {
        let interval = event.startDate.timeIntervalSinceReferenceDate
        return "calshow:\(interval)"
    }
    
    private func eventTitle(for session:Session) -> String {
        /* prefer counter.note, otherwise color name */
        var name = session.day?.bubble?.note ?? session.day?.bubble?.color.displayName ?? ""
        
        if session.hasPlaceholderEvent {
            name = "⚠️ read notes! " + name
        }
        
        let lapCount = session.runModes?.reduce(0) { $0 + $1.lapCount } ?? 0
        
        let latestNote = session.latestNote ?? ""
                        
        let title = name + " |" + lapCount.string + "|" + " \(latestNote)"
        return title
    }
    
    private func userCalNotes(for notes:String?) -> String {
        guard let notes else { return "" }
        
        let splits = notes.split(separator: "Add notes below the line")
        return "\n\nAdd notes below the line" + String(splits.last ?? "")
    }
    
    /*
     do not forget to add key to info.plist!
     check perimission for each operation, and bubble.calendarEnabled
     create app Calendar, do not add events to Inbox. What if user wants to delete all events at once?
     */

    private lazy var eventStore = EKEventStore()
    
    private var calendarSource:EKSource? {
        //first choice
        let iCloud = eventStore.sources.first { $0.sourceType == .calDAV }
        
        //second choice
        let local = eventStore.defaultCalendarForNewEvents?.source
        
        return iCloud ?? local
    }
    
    //it was granted once, but maybe user revoked permission in Settings App
    var permissionRequested:Bool {
        UserDefaults.shared.bool(forKey: "calPermissionRequested")
    }
    
    func openEvent(_ eventID:String) {
        //key window currently receives keyboard inputs or user gestures
        eventStore.requestFullAccessToEvents { [self] (granted, error) in
            if granted {
                let retrievedEvent = eventStore.event(withIdentifier: eventID)
                
                if let event = retrievedEvent {
                    DispatchQueue.main.async {
                        let eventViewController = EKEventViewController()
                        eventViewController.event = event
                        eventViewController.allowsEditing = true
                        eventViewController.allowsCalendarPreview = true
                        
                        let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
                        
                        if let viewController = windowScene?.keyWindow?.rootViewController {
                            let navigationController = UINavigationController(rootViewController: eventViewController)
                            viewController.present(navigationController, animated: true, completion: nil)
                        }
                    }
                }
            }
        }
    }
    
    var userAllows:Bool {
        let permission = EKEventStore.authorizationStatus(for: .event)
//        return permission == .writeOnly || permission == .fullAccess
        return permission == .fullAccess
    }

    var serviceStatus:EKAuthorizationStatus {
        EKEventStore.authorizationStatus(for: .event)
    }

    func calendar(for name:String?) -> EKCalendar? {
        guard let name else { return nil }
                
        let source = eventStore.sources.filter { $0.sourceType == .calDAV }.first
        let calendar = source?
            .calendars(for: .event)
            .filter { $0.title == name }
            .first
        
        return calendar
    }

    func cal(for id:String?) -> EKCalendar? {
        guard let id else { return nil }

        let source = eventStore.sources.filter { $0.sourceType == .calDAV }.first
        let calendar = source?
            .calendars(for: .event)
            .filter { $0.calendarIdentifier == id }
            .first

        return calendar
    }

    private func createCalendar() -> EKCalendar? {
        let calendar = EKCalendar(for: .event, eventStore: eventStore)
        
        guard let calendarSource else { return nil }
        
        calendar.source = calendarSource //iCloud source should be
        calendar.cgColor = Color.blue.cgColor
        calendar.title = "EZ"
        
        do {
            try eventStore.saveCalendar(calendar, commit: true)
            
            //save calendarID
            UserDefaults.shared.set(
                calendar.calendarIdentifier, forKey: "calendarID"
            )
            
            return calendar
        } catch let error {
            print("error saving calendar \(error.localizedDescription)")
            return nil
        }
    }
    
    private var EZCalendar:EKCalendar? {
        let iCloudSource = eventStore.sources.filter { $0.sourceType == .calDAV }
        let calendars = iCloudSource.first.map { $0.calendars(for: .event) }

        let id = UserDefaults.shared.value(forKey: "calendarID") as? String
        let result = calendars?.filter { $0.calendarIdentifier == id }.first

        return result
    }
    
    static let shared = CalManager()
    
    private init() {
    }
}

extension CalManager {
    enum RefreshReason {
        case title
        case notesAndTitle
    }
    
    private var noteSupplement:String {
"""
\n
Add notes below the line
-------------------------


"""
    }
}
