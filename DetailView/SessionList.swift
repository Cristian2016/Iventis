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

struct SessionList:View {
    @Binding var needlePosition:Int
    @Query private var sessions:[Session]
    private let bubble:Bubble
    
    @Environment(ViewModel.self) private var viewModel
    
    // MARK: -
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack {
                    ForEach (sessions) { session in
                        VStack {
                            SessionCell(session: session)
                            lockLabel(session)
                        }
                    }
                }
            }
            .onChange(of: needlePosition) {
                handle(needlePosition: $1, proxy)
            }
            .onChange(of: sessions.count) {
                if $1 == 1 { needlePosition = -1 }
            } //1
            .frame(height: 120)
        }
        .padding(.leading)
    }
    
    // MARK: - Lego
    @ViewBuilder
    private func lockLabel(_ session:Session) -> some View {
        let isMostRecent = bubble.latestSession == session
        
        if isMostRecent {
            let image = session.isClosed ? "lock.fill" : "lock.open.fill"
            let title = session.isClosed ? "Closed" : "Open"
            
            Label(title, systemImage: image)
                .contentTransition(.symbolEffect(.replace.downUp))
                .font(.system(size: 20))
        }
    }
    
    private var selectionNeedle: some View {
        ZStack {
            Image(systemName: "arrowtriangle.down.fill")
                .foregroundStyle(.red)
                .font(.system(size: 20))
            Divider()
                .frame(width: 40)
        }
        .offset(y: -8)
    }
    
    // MARK: -
    private func sessionRank(of session:Session) -> Int {
        sessions.count - Int(sessions.firstIndex(of: session)!)
    }
    
    private func shouldShowNeedle(for session:Session) -> Bool {
        let sessionRank = sessionRank(of: session)
        
        if needlePosition == -1, sessionRank  == sessions.count {
            return true
        } else {
            return  sessionRank == needlePosition ? true : false
        }
    }
    
    private func handle(needlePosition newPosition:Int, _ proxy: ScrollViewProxy) {
        withAnimation {
            proxy.scrollTo(newPosition == -1 ?
                           sessions.count : newPosition, anchor: .center)
        }
    }
    
    //MARK: - init
    init(_ needlePosition:Binding<Int>, _ bubble:Bubble) {
        _needlePosition = needlePosition
        self.bubble = bubble
        
        let rank = bubble.rank
        let predicate = #Predicate<Session>{ $0.bubble?.rank == rank }
        
        let sort = SortDescriptor(\Session.created, order: .reverse)
        
        _sessions = Query(filter: predicate, sort: [sort], animation: .default)
    }
}
