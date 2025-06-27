//
//  PopoverView.swift
//  EZ
//
//  Created by Cristian Lapusan on 12.04.2025.
//

import SwiftUI

struct PopoverView: View {
    let content:Content
    @State private var expandImage = false
    
    var body: some View {
        ScrollView {
            VStack {
                if let title = content.title {
                    Text(title)
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                content.image?
                    .resizable()
                    .scaledToFit()
                    .frame(height: 100)
                    .onTapGesture {
                        expandImage.toggle()
                    }
                
                Text(content.body)
                    .font(.title3)
            }
        }
        .padding()
        .background(in: .rect(cornerRadius: 10))
        .frame(height: content.image != nil ? 230 : 170)
        .presentationCompactAdaptation(.popover)
        .popover(isPresented: $expandImage) {
            VStack {
                ScrollView([.horizontal, .vertical]) {
                    content.image?
                        .resizable()
                        .scaledToFit()
                }
                
                Text("On the left two named counters: 'Out' and 'Gym'. On the right two calendar events. If counter and calendar names coincide, all events created by the counter will be automatically sent to the corresponding calendar. To create a custom calendar: Open 'Calendar App' > Select 'Calendars' > 'Add Calendar' > 'Add Calendar' Option > Enter calendar name.")
            }
            .padding()
            .presentationDragIndicator(.visible)
            .onTapGesture {
                expandImage.toggle()
            }
        }
    }
}

extension PopoverView {
    struct Content {
        let title:LocalizedStringKey?
        let body:LocalizedStringKey
        
        var image:Image?
        
        init(title: LocalizedStringKey? = nil,
             body: LocalizedStringKey,
             image: Image? = nil) {
            
            self.title = title
            self.body = body
            self.image = image
        }
        
        static func willMove(_ sessionMove:SessionMove) -> Content {
            let target = sessionMove.targetName
            let source = sessionMove.sourceName
            
            return Content(title: "Move Session", body: "This session will move as soon as both '\(source)' and '\(target)' counters will have all their sessions finished. To finish a session, long tap the counter.")
        }
        
        static func wasMoved(_ sessionMove:SessionMove) -> Content {
            let source = sessionMove.sourceName
            return Content(title: "Moved Session", body: "This session moved from '\(source)'.")
        }
        
        nonisolated(unsafe) static let palette = Content(body: "A counter runs either in stopwatch or timer mode. To change run mode: swipe left on the counter > Select 'Control'.")
        
        nonisolated(unsafe) static let durationPicker = Content(body: "Long tap duration to delete. Drag panel down to save.")
        
        nonisolated(unsafe) static let activeSession = Content(title: "\(String.openSession) Session", body: "\(String.openSession) sessions record user activity. To \(String.closeSession) a session, long tap the counter.")
        
        nonisolated(unsafe) static let stopwatchRunMode = Content(title: "Stopwatch Mode", body: "Long tap to delete.")
        
        nonisolated(unsafe) static let timerRunMode = Content(title: "Timer Mode", body: "Touch and hold to delete.")
        
        nonisolated(unsafe) static let day = Content(title: "Day", body: "Long tap to delete. Deleting day does not remove calendar events.")
        
        nonisolated(unsafe) static let calendarToggleON = Content(title: "Auto-Cal ON", body: "Auto-saves \(String.closedSession.lowercased()) sessions as calendar events. To end an active session, long tap the counter.")
        
        nonisolated(unsafe) static let calendarToggleOFF = Content(title: "Auto-Cal OFF", body: "Auto-save for calendar event creation is disabled. To manually create calendar events, long tap a session.")
        
        nonisolated(unsafe) static let runModeChange = Content(body: "To change a counter's run mode: swipe left on the counter > select 'Control'. \(Text("Available options: 'Stopwatch', 'Timer' 'Presets' and 'Recents'.").foregroundStyle(.secondary))")

        nonisolated(unsafe) static let tapLongTap = Content(title: "Taps and Long Taps", body: "Long tap counter to end an active session. If Auto-Cal is ON, the ended session will be saved as a calendar event. Long tap sessions, run modes, and laps for more options.")

        static func lapNoteHint(for note:String?) -> Content {
            Content(body: "**'\(note ?? "this note")'** will be the note of the first lap when the counter starts. Long tap note to delete.")
        }
    }
}

#Preview {
    PopoverView(content: .activeSession)
}
