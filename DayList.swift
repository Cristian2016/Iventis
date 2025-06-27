//
//  DayList.swift
//  EZ
//
//  Created by Cristian Lapusan on 22.03.2025.
//⚠️ fucking LazHStack updates correctly only if LazyHStack.id explicitly added

import SwiftUI
import SwiftData
import MyPackage

struct DayList:View {
    @Environment(ViewModel.self) private var viewModel
    @State private var showCalendarAlert = false
    @State private var show = false
    
    @Binding var needlePosition:Int
    @Query private var days:[Day]
    private var bubble:Bubble
            
    //MARK: -
    var body: some View {
        ScrollViewReader { proxy in
            if show {
                ScrollView(.horizontal) {
                    LazyHStack {
                        ForEach(days) { day in
                            let rank = dayRank(of: day)
                            
                            DayCell(
                                needlePosition: $needlePosition,
                                dayRank: rank,
                                day: day
                            )
                            .id(rank)
                            .overlay(alignment: .top) {
                                if showNeedle(for: rank) {
                                    SelectionNeedle
                                }
                            }
                        }
                    }
                    .id(UUID()) //⚠️
                }
                .frame(height: 84)
                .transition(.slide)
                .onChange(of: needlePosition) { handle(needlePosition: $1, proxy) }
                .onChange(of: days) { _, _ in
                    handleDayChange()
                }
            }
        }
        .scrollIndicators(.hidden)
        .padding(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .scrollClipDisabled() //so that needle appears
        .task { shouldAnimateTransition() }
    }
    
    //MARK: -
    private var SelectionNeedle: some View {
        Image(systemName: "arrowtriangle.down.fill")
            .foregroundStyle(.red)
            .font(.system(size: 22))
            .offset(y: -8)
    }
    
    // MARK: -
    private func showNeedle(for rank:Int) -> Bool {
        needlePosition == rank
    }
    
    private func handleDayChange() {
        if let latestDay = bubble.latestDay {
            let rank = dayRank(of: latestDay)
            needlePosition = rank
        }
    }
    
    private func shouldAnimateTransition() {
        let animation:Animation? = bubble.isFirstDay ? .default : nil
        
        withAnimation(animation) {
            show = true
            bubble.isFirstDay = false
        }
    }
    
    private func dayRank(of day:Day) -> Int {
        days.count - (days.firstIndex(of: day) ?? 0)
    }
    
    private func handle(needlePosition newPosition:Int, _ proxy: ScrollViewProxy ) {
        
        let position = newPosition == DetailView.needleInitialValue ? days.count : newPosition
        
        withAnimation {
            proxy.scrollTo(position, anchor: .zero)
        }
    }
    
    //MARK: -
    init?(_ show:Bool,
          for bubble: Bubble,
          _ needlePosition:Binding<Int>) {
        
        guard show else { return nil }
        
        let id = bubble.persistentModelID
        
        self.bubble = bubble
        
        let predicate = #Predicate<Day> {
            $0.bubble?.persistentModelID == id
            && !$0.markedForDeletion
        }
        
        let sort = SortDescriptor(\Day.date, order: .reverse)
        let descriptor = FetchDescriptor<Day>(predicate: predicate, sortBy: [sort])
        
        _days = Query(descriptor, animation: .default)
        
        _needlePosition = needlePosition
    }
}

struct DayCell:View {
    @State private var showPopover = false
    @Environment(ViewModel.self) private var viewModel
    @Binding var needlePosition:Int
    let dayRank:Int
    var day:Day
            
    private var weekDayStringAndNumber:(weekdDay:String, number:String) {
        let splits = day.date.shortDay.split(separator: " ")
        return (String(splits.first ?? ""), String(splits.last ?? ""))
    }
    
    private var isToday:Bool {
        day.date.day == Date.now.day
    }
    
    var body: some View {
        if !day.markedForDeletion {
            let value = weekDayStringAndNumber
            let color = isToday ? Color.red : .primary
            
            Circle()
                .fill(.listSectionBackground)
                .overlay { CircleStroke() }
                .overlay {
                    VStack {
                        Text(value.weekdDay)
                            .font(.system(size: 16))
                        Text(value.number)
                            .font(.system(size: 26))
                            .foregroundStyle(color)
                    }
                    .fontWeight(.medium)
                    .disabled(true)
                }
                .onTapGesture { userTapsDay() }
                .contextMenu {
                    Section {
                        DeleteButton
                    } header: {
                        Text("Day")
                    }
                }
                .frame(height: 80)
                .popover(isPresented: $showPopover) {
                    PopoverView(content: .day)
                }
        }
    }
    
    //MARK: -
    private var needleNotSet:Bool { needlePosition == DetailView.needleInitialValue }
    
    private var DeleteButton:some View {
        Button(role: .destructive) {
            Task {
                await viewModel.delete(day: day)
            }
        } label: {
            Label("Delete Day", systemImage: "xmark")
            
            if day.hasEvents {
                Text("Keeps calendar events")
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    private var isLatestDay:Bool { day == day.bubble?.latestDay }
    
    private func userTapsDay() {
        guard needlePosition != dayRank else {
            withAnimation {
                showPopover.toggle()
            }
            return
        }
        
        UserFeedback.singleHaptic(.light)
        
        let isLatestDay = day.bubble?.latestDay == day
        
        withAnimation {
            needlePosition = isLatestDay ? DetailView.needleInitialValue : dayRank
        }
    }
    
    private var sessionCount:String {
        String(day.sessionCount)
    }
    
    //MARK: -
    init(needlePosition: Binding<Int>, dayRank: Int, day: Day) {
        _needlePosition = needlePosition
        self.dayRank = dayRank
        self.day = day
    }
}

extension DayCell {
    struct CircleStroke:View {
        var body: some View {
            Circle()
                .strokeBorder(.quaternary, lineWidth: 1)
        }
    }
}
