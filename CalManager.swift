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
            print("permission granted already")
            return true
        }
        
        do {
            let success = try await eventStore.requestFullAccessToEvents()
            if success {
                UserDefaults.shared.set(true, forKey: "calPermissionRequested")
                setup()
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
        
        let counterName = session.day?.bubble?.note
        let matchingCalendar = calendar(for: counterName)
        
        if let matchingCalendar { //1st option
            //matching calendar found, use this one for the event
            self.calendar = matchingCalendar
        } else { //fallback
            ensureCalendar()
        }
        
        let event = EKEvent(eventStore: eventStore)
        event.calendar = calendar
        event.title = "⚠️ read notes! " + eventTitle(for: session)
        event.startDate = session.firstRunMode?.firstLap?.start ?? .now
        event.endDate = event.startDate.addingTimeInterval(1800)
        event.alarms = nil
        event.notes = """
        ⚠️ Event placeholder. 
        Long tap the counter to:
        - close the session and
        - create the actual event.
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
        
        let counterName = session.day?.bubble?.note
        let matchingCalendar = calendar(for: counterName)
        
        if let matchingCalendar { //1st option
            //matching calendar found, use this one for the event
            self.calendar = matchingCalendar
        } else { //fallback
            ensureCalendar()
        }
        
        let event = EKEvent(eventStore: eventStore)
        event.calendar = calendar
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
    private var calendar:EKCalendar?
    
    private lazy var eventStore = EKEventStore()
    
    private var calendarSource:EKSource? {
        //first choice
        let iCloud = eventStore.sources.first { $0.sourceType == .calDAV }
        
        //second choice
        let local = eventStore.defaultCalendarForNewEvents?.source
        
        return iCloud ?? local
    }
    
    //user has granted access already
    private var calendarID:String? {
        UserDefaults.shared.string(forKey: "calendarID")
    }
    
    //it was granted once, but maybe user revoked permission in Settings App
    var userPermissionGranted:Bool {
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
        return permission == .writeOnly || permission == .fullAccess
    }
    
    /* ⚠️ calendar.identifier must be stored in the cloud and locally on the app as well */
    func ensureCalendar() {
        self.calendar = EZCalendar ?? createCalendar()
    }
        
    private func calendar(for name:String?) -> EKCalendar? {
        guard let name else { return nil }
                
        let source = eventStore.sources.filter { $0.sourceType == .calDAV }.first
        let calendar = source?
            .calendars(for: .event)
            .filter { !$0.title.commonItems(with: name).isEmpty }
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
        let result = calendars?.filter { $0.title == "EZ" }.first
        
        return result
    }
    
    static let shared = CalManager()
    
    private init() {
        if userAllows {
            setup()
        }
    }
    
    //look for calID in IserDefaults. If not found, ask store to search for EZ calendar
    private func setup() {
        if let calendarID {
            self.calendar = EKEventStore().calendar(withIdentifier: calendarID)
                        
        } else {
            guard let existingCalendar = EZCalendar else {
                ensureCalendar()
                return
            }
            
            self.calendar = existingCalendar
            let calendarIdentifier = existingCalendar.calendarIdentifier
            
            UserDefaults.shared.set(calendarIdentifier, forKey: "calendarID")
        }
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
