//
//  BubbleDetailView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 02.11.2024.
//

import SwiftUI
import SwiftData

struct SizeKey: PreferenceKey {
    static let defaultValue = CGFloat(10)
    
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        let nextValue = nextValue()
        print("reduce", value, nextValue)
        value = nextValue
    }
}

struct DetailView: View {
    private var bubble:Bubble
    @Query private var sessions:[Session]
    @Environment(\.verticalSizeClass) private var sizeClass
    @State private var needlePosition = -1
    @Environment(ViewModel.self) private var viewModel
    
    private var isPortrait:Bool { sizeClass == .regular }
    
    var body: some View {
        let isPortrait = sizeClass == .regular
        
        if !bubble.markedForDeletion {
            if isPortrait {
                List {
                    BubbleCell(bubble: bubble)
                        .listRowInsets(.bubbleList)
                        .onTapGesture {
                            viewModel.secretary.path = []
                        }
                        .onLongPressGesture {
                            print("show bubble names")
                        }
                }
                .scrollDisabled(true)
                .listStyle(.plain)
                .frame(maxHeight: isPortrait ? 130 : .infinity)
                .navigationTitle(title)
                .toolbar { ToolbarItem { SleepDisplayButton() }}
                
                SessionList($needlePosition, bubble)
                LapTabs($needlePosition, bubble)
            } else {
                MaxBubbleCell(bubble: bubble)
            }
        }
    }
    
    init(bubble: Bubble) {
        self.bubble = bubble
        
        let rank = bubble.rank
        let predicate = #Predicate<Session>{ $0.bubble?.rank == rank }
        
        let sort = SortDescriptor(\Session.created, order: .reverse)
        
        _sessions = Query(filter: predicate, sort: [sort], animation: .default)
    }
    
    private var title:String {
        bubble.isTimer ? bubble.initialClock.hms : bubble.color.displayName
    }
}

#Preview {
    let bubble = Bubble(.stopwatch, .red)
    let viewModel = ViewModel.shared
    
    DetailView(bubble: bubble)
        .modelContainer(viewModel.container)
        .environment(viewModel)
}
