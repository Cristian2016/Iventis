//
//  BottomDetailView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 03.11.2024.
//1 scrollView's outermost layout
//2 configures LazyHStack (outermost layout) as scroll target layout

import SwiftUI
import MyPackage
import SwiftData

struct DayTabs: View {
    @State private var scrollPosition:Int?
    
    @Binding var needlePosition:Int
    
    @Environment(ViewModel.self) private var viewModel
    
    @Query private var days:[Day]
    private var bubble:Bubble
        
    //MARK: -
    var body: some View {
        if !days.isEmpty {
            ScrollView(.horizontal) {
                HStack {
                    Content
                }
                .scrollTargetLayout() //2
            }
            .padding(.vertical)
            .scrollTargetBehavior(.viewAligned)
            .scrollIndicators(.hidden)
            .scrollPosition(id: $scrollPosition)
            .onChange(of: needlePosition) { handle(newNeedlePosition: $1) } //1
            .onChange(of: scrollPosition) { needlePosition = $1 ?? 666 }
        }
    }
    
    //MARK: -
    private var Content:some View {
        ForEach(days) { day in
            let rank = dayRank(of: day)
            
            SessionList(for: day, $needlePosition)
                .containerRelativeFrame(.horizontal)
                .id(rank)
        }
    }
    
    //MARK: -
    private func handle(newNeedlePosition:Int) {
        if scrollPosition != newNeedlePosition {
            withAnimation {
                scrollPosition = newNeedlePosition
            }
        }
    }
    
    private func dayRank(of day:Day) -> Int {
        days.count - (days.firstIndex(of: day) ?? 0)
    }
    
    private var hint:LocalizedStringKey {
        bubble.hasCalendar ? "Closed sessions are automatically saved as calendar events. Long tap the counter to \(String.closeSession) an \(String.openSession.lowercased()) session." : "Tap \(Image.syncOFF) to automatically save closing sessions as calendar events. Long tap the counter to \(String.closeSession) an \(String.openSession.lowercased()) session."
    }
    
    // MARK: -
    init?(for bubble:Bubble, _ needlePosition:Binding<Int>) {
        _needlePosition = needlePosition
        
        self.bubble = bubble
        
        let bubbleRank = bubble.rank
        let predicate = #Predicate<Day>{
            $0.bubble?.rank == bubbleRank &&
            !$0.markedForDeletion
        }
        
        let sort = SortDescriptor(\Day.date, order: .reverse)
        
        _days = Query(filter: predicate, sort: [sort], animation: .default)
    }
}
