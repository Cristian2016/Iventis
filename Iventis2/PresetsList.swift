//
//  PresetsList.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 28.12.2024.
//

import SwiftUI
import MyPackage
import SwiftData

struct PresetsList: View {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.sizeCategory) private var fontCategory

    @Environment(ViewModel.self) private var viewModel
    let bubbleColor:Bubble.Color
    
    ///-1 added to make sure view looks good both in portrait and landscape
    private let minutes:[TimeInterval] = [ 3, 5, 10, 15, 20,
                                           30, 45, 60,
                                           90, 120]
    
    private let minutes1:[TimeInterval] = [ 3, 5, 10, 15, 20,
                                           30, 45, 60,
                                           90, 120, -1, -1]
    
    var body: some View {
        let isPortrait = isPortrait
        
        let adjustedMinutes = isPortrait ? minutes : minutes1
        
        let rowCount = isPortrait ? 2 : 4
        let outerRange = 0..<rowCount
        let x = adjustedMinutes.count/rowCount
        let innerRange = 0..<x

        ScrollView(.horizontal) {
            VStack(alignment: .leading) {
                ForEach(outerRange, id: \.self) { outerIndex in
                    HStack {
                        ForEach(innerRange, id: \.self) { innerIndex in
                            let value = adjustedMinutes[outerIndex * x + innerIndex]
                            
                            timer(value: value)
                        }
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func timer(value:TimeInterval) -> some View {
        if value != -1 {
            TimerButton(duration: (value * 60).hms)
                .onTapGesture {
                    createTimer(value: value)
                }
        }
    }
    
    private func createTimer(value:TimeInterval) {
        viewModel.secretary.palette(.dismiss)
        
        Task {
            await viewModel.createBubble(.timer(value * 60), color: bubbleColor)
        }
    }
    
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }
}

#Preview {
    PresetsList(bubbleColor: .mint)
        .environment(ViewModel.shared)
}

struct RecentsList:View {
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    @Query(sort: [SortDescriptor(\RecentDuration.lastUsed, order: .reverse)], animation: .default) private var recentDurations:[RecentDuration]
    
    let bubbleColor:Bubble.Color
    
    private func durations(rows:Int) -> [RecentDuration] {
        let extraDuration = RecentDuration(value: -1)
        var copy = recentDurations
        copy.append(contentsOf: [extraDuration, extraDuration])
        return copy
    }
    
    //MARK: -
    private let rowLength = 3
    private var rowCount:Int { verticalSizeClass == .regular ? 2 :  4 }
    private var gridSize:Int { rowLength * rowCount }
    
    //MARK: -
    var body: some View {
        let rowCount = rowCount
        let rowRange = 0..<rowCount
        let durations = durations(rows: rowCount)
        let rowLength = durations.endIndex/rowCount
        let innerRange = 0..<rowLength
        
        if recentDurations.isEmpty {
            emptyView
        } else {
            ScrollView(.horizontal) {
                VStack(alignment: .leading) {
                    ForEach(rowRange, id: \.self) { rowIndex in
                        HStack {
                            ForEach(innerRange, id: \.self) { innerIndex in
                                let index = rowIndex * rowLength + innerIndex
                                let duration = durations[index]
                                
                                timer(value: duration.value)
                                    .onTapGesture {
                                        duration.lastUsed = .now
                                        createTimer(value: duration.value)
                                    }
                                    .onLongPressGesture {
                                        UserFeedback.singleHaptic(.medium)
                                        viewModel.delete(duration)
                                    }
                            }
                        }
                    }
                }
            }
            .overlay(alignment: .bottom) {
                if recentDurations.count < 3 {
                    Text("Long tap duration to delete.")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    @ViewBuilder
    private func timer(value:TimeInterval) -> some View {
        TimerButton(duration: (value).hms)
            .opacity(value == -1 ? 0.0 : 1.0)
    }
    
    private func createTimer(value:TimeInterval) {
        viewModel.secretary.palette(.dismiss)
        
        Task {
            await viewModel.createBubble(.timer(value), color: bubbleColor)
        }
    }
    
    private var emptyView:some View {
        ContentUnavailableView {
            Text("Recent durations are shown here. Tap 'Timer' to add new duration.")
                .foregroundStyle(.secondary)
                .myFont(.title3, lineLimit: 3)
        }
    }
}
