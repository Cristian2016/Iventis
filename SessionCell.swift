//
//  SessionCell1.swift
//  EZ
//
//  Created by Cristian Lapusan on 11.04.2025.
//

import SwiftUI
import SwiftData
import MyPackage

extension Timer {
    static func fire(interval: TimeInterval) -> Timer.TimerPublisher {
        Timer.TimerPublisher(interval: 4.0, runLoop: .main, mode: .common)
    }
}

struct SessionCell: View {
    @Environment(\.needlePosition) private var needlePosition
    
    @Environment(\.modelContext) private var modelContext
    @Environment(ViewModel.self) private var viewModel
    
    @AppStorage(.Storage.showSessionStartDate) private var showSessionDate = true
    var session:Session
            
    private var layout:AnyLayout {
        session.isExpanded ?  AnyLayout(VStackLayout()) : AnyLayout(ZStackLayout())
    }
    
    private var container:ModelContainer {
        modelContext.container
    }
    
    //MARK: -
    var body: some View {
        if !session.markedForDeletion {
            VStack {
                let sessionDuration = session.duration.hms
                
                HStack {
                    MovedLabel(session)
                    
                    HStack(alignment: .firstTextBaseline) {
                        DurationLabel(sessionDuration)
                        
                        if !session.isClosed, let latestLap = session.latestRunMode?.latestLap {
                            
                            RunningLabel(lap: latestLap)
                        }
                        
                        SessionDate(showSessionDate, session)
                    }
                    
                    Spacer()
                }
                .modifier(SessionCellModifier())
                .interceptsGestures()
                .font(.title)
                .contextMenu {
                    ContextMenu //bookmark and delete
                }
                .onTapGesture {
                    withAnimation {
                        session.isExpanded.toggle()
                    }
                }
                .overlay(alignment: .trailing) {
                    HStack {
                        CalendarLabel(session.hasEvent, session)
                        
                        BookmarkLabel(session.bookmarked)
                            .background {
                                let image = session.isExpanded ? Image.downChevron :
                                Image.forwardChevron
                                
                                image
                                    .opacity(session.bookmarked ? 0.0 : 1.0)
                                    .foregroundStyle(.secondary)
                                    .imageScale(.medium)
                            }
                    }
                    .padding(.trailing, 10)
                }
                .zIndex(1)
                
                if session.isExpanded {
                    layout {
                        RunModeList1(session)
                            .padding(.bottom, 10)
                    }
                    .zIndex(0)
                    .transition(.move(edge: .top))
                }
            }
            .clipped() //⚠️ makes collapsing RunModeList invisible
            .padding(.bottom, 8)
        }
    }
    
    //MARK: -
    @ViewBuilder
    private func DurationLabel(_ duration:String) -> some View {
        if duration != "0s" {
            Text(duration)
        }
    }
    
    private var ContextMenu:some View {
        Section {
            BookmarkButton
            MoveButton
            Divider()
            AddCalendarEventButton
            Divider()
            DeleteButton
        } header: {
            let isClosed = session.isClosed
            let title = isClosed ? "Ended Session" : "\(String.openSession) Session"
            Text(title)
        }
    }
    
    private var AddCalendarEventButton:some View {
        let isSessionOpen = session.isClosed ? false : true
        
        let sessionHasEvent = session.hasEvent
        let title = sessionHasEvent ? dict[3]! : isSessionOpen ? dict[5]! : dict[4]!
        let image = sessionHasEvent ? "bubble.delete" : "calendar"
        
        let userAllows = CalManager.shared.userAllows
        
        //red or primary color
        let role:ButtonRole? = sessionHasEvent ? .destructive : nil
        let hasCalendar = bubbleHasCalendar
        let sessionID = session.persistentModelID
        
        let createPlaceholder = isSessionOpen && !hasCalendar
        
        return Button(role: role) {
            if sessionHasEvent {
                viewModel.removeEvent(for: sessionID)
            } else {
                if createPlaceholder {
                    Task {
                        await viewModel.createPlaceholder(for: sessionID)
                    }
                } else {
                    viewModel.createEvent(for: sessionID)
                }
            }
        } label: {
            Label(title, image: image)
            
            if session.isClosed { Text("Calendar App") }
            
            if !sessionHasEvent {
                if isSessionOpen {
                    let hint = hasCalendar ? dict[0]! : dict[1]!
                    Text(hint)
                }
                
                if !userAllows {
                    let text = dict[2]!
                    SmallAlert(text)
                }
            }
        }
        .disabled(isSessionOpen && hasCalendar ? true : false)
    }
    
    private let dict = [0:"Placeholder event.",
                        1:"Placeholder event.",
                        2:"⚠️ Permission Required.",
                        3:"Delete Event",
                        4:"Add Event",
                        5: "Add Event"]
    
    private func SmallAlert(_ text:String) -> some View {
        Text(text)
            .minimumScaleFactor(0.1)
            .lineLimit(2)
    }
    
    private var BookmarkButton:some View {
        let title = session.bookmarked ? "Unbookmark" : "Bookmark"
        let image = session.bookmarked ? "bookmark.slash" : "bookmark"
        
        return Button(title, systemImage: image) {
            session.bookmarked.toggle()
            try? session.modelContext?.save()
        }
    }
    
    private var MoveButton:some View {
        Button {
            viewModel.secretary.sessionMoveOverlay(.show, session: session)
        } label: {
            Label("Move", systemImage: "arrow.up.right")
        }
    }
    
    private var DeleteButton:some View {
        Button(role: .destructive) {
            Task {
                await viewModel.deleteSession(session: session)
            }
        } label: {
            Label("Delete Session", systemImage: "xmark")
            
            if session.hasEvent {
                Text("Keeps calendar event.")
            }
        }
    }
    
    //MARK: -
    private var showLockLabel:Bool {
        (session == session.day?.bubble?.latestSession) && !(session.isClosed)
    }
    
    private var isCurrentSession:Bool { session == session.day?.latestSession }
    
    private var needleNotSet:Bool { needlePosition.wrappedValue == -1 }
    
    private var bubbleHasCalendar:Bool {
        session.day?.bubble?.hasCalendar ?? false
    }

    //MARK: -
    init?(_ session:Session?) {
        guard let session else { return nil }
        self.session = session
    }
}

extension SessionCell {
    struct RunningLabel:View {
        private var lap:Lap
        
        var body: some View {
            let value = lap.runMode?.session?.day?.bubble?.updater.smallDisplay
            let showDivider = lap.runMode?.session?.duration ?? 0 != 0
            
            HStack {
                if showDivider { divider() }
                
                Text("\(value ?? "\(Image.plus) Lap Note")")
                    .foregroundStyle(.green)
                    .monospacedDigit()
            }
        }
        
        init?(lap: Lap) {
            guard (lap.runMode?.isRunning ?? false) else { return nil }
            
            self.lap = lap
        }
    }
}

extension SessionCell {
    struct Background:View {
        var body: some View {
            RoundedRectangle(cornerRadius: 8)
                .fill(.listSectionBackground)
                .strokeBorder(.quaternary)
        }
    }
    
    struct CapsuleBackground:View {
        var body: some View {
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(.tertiary)
        }
    }
    
    struct MovedLabel:View {
        @State private var showPopup = false
        private var moveStatus:SessionMove.MoveStatus
        private let session:Session
        
        var body: some View {
            let image = moveStatus == .willMove ? "markedToMove" : "sessionMoved"
            
            Image(image)
                .imageScale(.medium)
                .padding(.trailing, 6)
                .onTapGesture {
                    withAnimation {
                        showPopup.toggle()
                    }
                }
//                .popover(isPresented: $showPopup) {
//                    let marked = moveStatus == .willMove
//                    let content:PopoverView.Content = marked ? .willMove(session) : .wasMoved(session)
//                    PopoverView(content: content)
//                }
        }
        
        init?(_ session:Session) {
            guard let moveStatus = session.moveStatus else { return nil }
            self.moveStatus = moveStatus
            self.session = session
        }
    }
    
    //ActiveImage
    struct ActiveLabel:View {
        @State private var showPopover = false
        
        var body: some View {
            Image("active")
                .onTapGesture {
                    withAnimation {
                        showPopover = true
                    }
                }
                .popover(isPresented: $showPopover) {
                    PopoverView(content: .activeSession)
                }
        }
        
        init?(_ show:Bool) {
            guard show else { return nil }
        }
    }

    struct SessionHint:View {
        @Binding var show:Bool
        
        private let timer = Timer.fire(interval: 4).autoconnect()

        var body: some View {
            Divider()
            Text("\(String.openSession) session. Long tap counter to \(String.closeSession).")
                .foregroundStyle(.secondary)
                .font(.body)
                .onReceive(timer) { _ in
                    withAnimation {
                        show = false
                    }
                }
        }
        
        init?(show: Binding<Bool>) {
            guard show.wrappedValue else { return nil }
            _show = show
        }
    }
}

extension SessionCell {
    struct SessionDate:View {
        @AppStorage(.Storage.showSessionEndDate) private var showSessionEndDate = false
        
        private let session:Session
        
        var body: some View {
            HStack {
                Text(session.openDate.hm)
                
                if let closeDate = session.closeDate, showSessionEndDate {
                    Text("- \(closeDate.hm)")
                }
            }
            .foregroundStyle(.secondary)
            .font(.subheadline)
            .fontDesign(.monospaced)
            .onAppear {
                showSessionEndDate = false
            }
        }
        
        init?(_ show:Bool, _ session:Session) {
            guard show else { return nil }
            self.session = session
        }
    }
}


struct RunModeList1:View {
    @Query private var runModes:[RunMode]
    
    private var session:Session
    
    var body: some View {
        if !session.isClosed {
            SessionList.UpNextBanner(for: session.day?.bubble)
        }
        
        ForEach(runModes) { runMode in
            //RunMode is filtered
            RunModeCell(runMode: runMode)
        }
    }
    
    init(_ session:Session) {
        self.session = session
        
        let id = session.persistentModelID
        let predicate = #Predicate<RunMode> {
            $0.session?.persistentModelID == id
            && !$0.markedForDeletion
        }
        
        let sorter = SortDescriptor(\RunMode.created, order: .reverse)
        
        let descriptor = FetchDescriptor(predicate: predicate, sortBy: [sorter])
        _runModes = Query(descriptor, animation: .default)
    }
}

extension SessionCell {
    struct BookmarkLabel:View {
        var body: some View {
            Image(systemName: "bookmark.fill")
                .foregroundStyle(.bookmark)
                .opacity(show ? 1.0 : 0.0)
                .imageScale(.large)
        }
        
        private let show:Bool
        init(_ show: Bool) {
            self.show = show
        }
    }
    
    struct CalendarLabel:View {
        @Environment(\.openURL) private var openURL
        private let session:Session
        
        var body: some View {
            if let sessionURL {
                Button {
                    openURL(sessionURL)
                } label: {
                    let isClosed = session.isClosed
                    let image = isClosed ? "calendar" : "calendarAlert"
                    
                    Image(image)
                        .imageScale(.large)
                        .fontWeight(.thin)
                }
                .tint(.primary)
            }
        }
        
        private var sessionURL:URL? {
            let eventURL = CalManager.shared.eventURL(for: session)
            shouldRemoveEventID(for: eventURL) //remove eventID for invalid URL
            return eventURL
        }
        
        private func shouldRemoveEventID(for url:URL?) {
            //if calendar event was deleted by the user in Calendar App, remove session.eventID as well
            if url == nil && session.hasEvent {
                session.eventIdentifier = nil
                try? session.modelContext?.save()
            }
        }
        
        init?(_ show:Bool, _ session:Session) {
            guard show else { return nil }
            self.session = session
        }
    }
}

#Preview {
    SessionCell(Session(day: nil))
        .environment(ViewModel.shared)
}
