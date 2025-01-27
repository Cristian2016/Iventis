//
//  BubbleDetail.swift
//  Timers
//
//  Created by Cristian Lapusan on 20.04.2022.
// References:
// how to detect scroll view stop https://stackoverflow.com/questions/65062590/swiftui-detect-when-scrollview-has-finished-scrolling
//1 reset needle if user deletes history [sessions.isEmpty] and starts bubble again [sessions is 1 now]

import SwiftUI
import MyPackage
import SwiftData
import Combine

struct SessionList:View {
    @Environment(ViewModel.self) private var viewModel
    
    @Binding var needlePosition:Int
    @Query private var sessions:[Session]
    private let day:Day
    
    @State private var hasCalendar:Bool
    
    private var closedSessionCount:Int {
        sessions.filter { $0.isClosed }.count
    }
    
    private var openSession:Session? {
        sessions.filter { !$0.isClosed }.first
    }
    
    // MARK: -
    var body: some View {
        ScrollView {
            //open session
            ActiveSessionCell(openSession)
            
            if openSession == nil && day.isLatest {
                UpNextBanner(for: day.bubble)
                    .padding(.bottom)
            }
            
            if closedSessionCount != 0 {
                ClosedSessionList(for: day)
            }
            
            Spacer(minLength: 150)
        }
    }
    
    // MARK: - Lego
    @ViewBuilder
    private var DragLabel:some View {
        if day.isLatest {
            Label("Drag for Options", systemImage: "chevron.compact.down")
                .labelStyle(TitleIcon_VStack())
                .font(.subheadline)
                .padding(.top)
        }
    }
    
    //MARK: - init
    init(for day:Day, _ needlePosition:Binding<Int>) {
        _needlePosition = needlePosition
        self.day = day
        
        let id = day.persistentModelID
        let predicate = #Predicate<Session>{
            $0.day?.persistentModelID == id
        }
        
        let sort = SortDescriptor(\Session.openDate, order: .reverse)
        
        _sessions = Query(filter: predicate, sort: [sort], animation: .default)
        
        _hasCalendar = State(initialValue: day.bubble?.hasCalendar ?? false)
    }
}

extension SessionList {
    struct UpNextBanner:View {
        @State private var showPopover = false
        @Environment(ViewModel.self) private var viewModel
        
        private let kind:Bubble.Kind
        private let bubble:Bubble
        
        private var description:LocalizedStringKey {
            switch kind {
                case .timer(let interval):
                    return "\(interval.hms) Timer"
                default:
                    return "Stopwatch"
            }
        }
        
        var body: some View {
            VStack {
                HStack {
                    Title
                    Spacer()
                    RunModeLabel
                        .modifier(StrokeBorder())
                }
                .modifier(DashedBorder())
                .font(.title2)
                .minimumScaleFactor(0.5)
                
                InfoView
                    .disableAnimation()
                    .padding(.horizontal, 10)
            }
            .onTapGesture {
                viewModel.secretary.controlOverlay(.show, for: bubble)
            }
            .transition(.asymmetric(insertion: .slide, removal: .opacity))
            .popover(isPresented: $showPopover) {
                let kind = bubble.isTimer ? "timer" : "stopwatch"
                
                let title:LocalizedStringKey = bubble.isTimer ? "Timer Mode" : "Stopwatch Mode"
                let text:LocalizedStringKey = "Up next this counter will run as \(kind). To switch between run modes, swipe left on counter and choose ‘Control’. Long tap run mode to delete."
                
                let content = PopoverView.Content(title: title, body: text)
                PopoverView(content: content)
            }
        }
        
        //MARK: -
        private var Title:some View {
            Text("Up Next")
                .fontWeight(.semibold)
                .font(.body)
        }
        
        @ViewBuilder
        private var RunModeLabel:some View {
            HStack {
                let image = bubble.kind == .stopwatch ? "stopwatch" : "timer"
                Image(systemName: image)
                
                Text(text)
                
            }
            .contentTransition(.numericText())
        }
        
        private var text:String {
            switch bubble.kind {
                case .stopwatch:
                    return "Stopwatch"
                    
                case .timer(let duration):
                    return duration.timerTitle
            }
        }
        
        @ViewBuilder
        private var InfoView:some View {
            if bubble.state == .brandNew {
                Text(upNextBannerHint)
                    .font(.body)
            }
        }
        
        private var BackgroundView:some View {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(.tertiary, style: .init(lineWidth: 1, lineCap: .butt, lineJoin: .round, dash: [5, 2], dashPhase: 1))
        }
        
        //MARK: -
        init?(for bubble: Bubble?) {
            guard let bubble else { return nil }
            
            let isClosed = bubble.latestSession?.isClosed ?? true
            
            if bubble.kindChangeID == bubble.latestRunMode?.kindChangeID && !isClosed { return nil }
            
            self.bubble = bubble
            self.kind = bubble.kind
        }
        
        //MARK: -
        private var upNextBannerHint:LocalizedStringKey {
            let kind = bubble.isTimer ? "timer" : "stopwatch"
            let text:LocalizedStringKey = "This counter will run as a \(kind). To change run mode: swipe left on the counter > select ‘Control’."
            
            return text
        }
    }
}

extension SessionList {
    struct ActiveSessionCell:View {
        @Environment(ViewModel.self) private var viewModel
        
        private let session:Session
        
        var body: some View {
            TestView3(
                headerText: "\(Image("active")) ACTIVE SESSION",
                hintText: hintText) {
                    SessionCell(session)
                }
        }
        
        private var hintText:LocalizedStringKey? {
            session.day?.sessionCount ?? -1 == 1 ? "Long tap counter to end." : nil
        }
        
        init?(_ session:Session?) {
            guard let session else { return nil }
            self.session = session
        }
    }
    
    struct ClosedSessionList:View {
        typealias Content = CircleConfirmationLabel.Content
        @Environment(ViewModel.self) private var viewModel
        
        @Query private var sessions:[Session]
        private var day:Day
        private var bubble:Bubble
        
        private var showHintText:Bool {
            day.sessions?.filter{ $0.isClosed }.count == 1
        }
        
        private var hintText:LocalizedStringKey? {
            showHintText ? "Long tap sessions." : nil
        }
        
        
        var body: some View {
            TestView3(headerText: "ENDED SESSIONS", footerText: totalDuration) {
                LazyVStack(pinnedViews: .sectionHeaders) {
                    ForEach(sessions) {
                        SessionCell($0)
                    }
                }
            }
        }
        
        private var totalDuration:String? {
            let closedSessions = sessions
                .filter { $0.isClosed }
            
            if closedSessions.endIndex == 1 {
                return nil
            }
            
            return closedSessions
                .reduce(0) { $0 + $1.duration }
                .hms
        }
        
        init?(for day:Day) {
            guard let bubble = day.bubble else { return nil }
            
            self.bubble = bubble
            self.day = day
            
            let id = day.persistentModelID
            
            let predicate = #Predicate<Session>{
                $0.day?.persistentModelID == id && $0.closeDate != nil
            }
            
            let sort = SortDescriptor(\Session.openDate, order: .reverse)
            
            _sessions = Query(filter: predicate, sort: [sort], animation: .default)
        }
    }
}

extension Image {
    static let markedToMove = Image("markedToMove")
    static let sessionMoved = Image("sessionMoved")
}

extension Image {
    static let autoCal = Image("calendar.enabled")
}
