//
//  BottomDetailView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 03.11.2024.
//
import SwiftUI
import MyPackage
import SwiftData

struct LapTabs: View {
    @Binding var needlePosition:Int
    @Query private var sessions:[Session]
    private let bubble:Bubble
            
    var body: some View {
        TabView (selection: $needlePosition) {
            ForEach(sessions) {
                LapList($0).tag(sessionRank(of:$0))
            }
        }
        .tabViewStyle(.page)
        .ignoresSafeArea()
        .onChange(of: needlePosition) {
            if $1 == sessions.count { withAnimation { needlePosition = -1 }}
        } //1
    }
    
    private func sessionRank(of session:Session) -> Int {
        sessions.count - (sessions.firstIndex(of: session) ?? 0)
    }
    
    // MARK: - Init
    init?(_ needlePosition:Binding<Int>, _ bubble:Bubble) {
        _needlePosition = needlePosition
        
        self.bubble = bubble
        
        let rank = bubble.rank
        let predicate = #Predicate<Session>{ $0.bubble?.rank == rank }
        
        let sort = SortDescriptor(\Session.created, order: .reverse)
        
        _sessions = Query(filter: predicate, sort: [sort], animation: .default)
    }
}
