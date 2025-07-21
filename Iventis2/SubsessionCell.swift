//
//  RunModeCell.swift
//  EZ
//
//  Created by Cristian Lapusan on 05.02.2025.
//

import SwiftUI
import SwiftData

struct RunModeCell: View {
    @Environment(ViewModel.self) private var viewModel
    private let runMode:RunMode
    private var laps:[Lap]
    
    private var closedLaps:[Lap] {
        laps.filter { $0.isClosed }
    }
    
    //latest lap is either running or closed
    private var runningLap:Lap? {
        !(laps.first?.isClosed ?? true) ? laps.first : nil
    }

    private var Background:some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(.listSectionBackground)
//            .strokeBorder(.quaternary)
    }

    var body: some View {
        if !runMode.markedForDeletion {
            VStack {
                Header(runMode: runMode)
                
                VStack(spacing: 0) {
                    LapCell(lap: runningLap)
                    
                    ForEach(closedLaps) {
                        LapCell(lap: $0)
                    }
                    
                    if runMode.lapCount > 1 {
                        Footer(runMode: runMode)
                    }
                }
                .padding(10)
                .background { Background }
                .padding(lapCellInsets)
                .interceptsGestures()
            }
        }
    }
    
    private let lapCellInsets = EdgeInsets(top: 0, leading: 28, bottom: 0, trailing: 10)
    
    init(runMode: RunMode) {
        self.runMode = runMode
        let sortedLaps = runMode.laps?.sorted { $0.start > $1.start }
        self.laps = sortedLaps ?? []
    }
}

extension RunModeCell {
    struct Header:View {
        @State private var showPopover = false
        @Environment(ViewModel.self) private var viewModel
        let runMode:RunMode
        
        var body: some View {
            HStack {
                Spacer()
                timerDoneLabel
                counterLabel
            }
            .padding(.horizontal)
            .padding(.init(top: 10, leading: 0, bottom: 6, trailing: 0))
            .interceptsGestures()
            .onTapGesture {
                withAnimation {
                    showPopover.toggle()
                }
            }
            .contextMenu {
                Section {
                    Button("Delete Run Mode", systemImage: "trash", role: .destructive) {
                        Task {
                            await viewModel.delete(runMode: runMode)
                        }
                    }
                } header: {
                    CountNounText(
                        prefix: "Run Mode: ", runMode.lapCount, "Lap"
                    )
                }
            }
            .popover(isPresented: $showPopover) {
                let isTimer = runMode.session?.day?.bubble?.isTimer ?? false
                let content = isTimer ? PopoverView.Content.timerRunMode : .stopwatchRunMode
                
                PopoverView(content: content)
            }
        }
        
        @ViewBuilder
        private var timerDoneLabel:some View {
            if runMode.timerKilled {
                Text("\(Image.checkmark)")
                    .modifier(StrokeBorder(.circle))
            }
        }
        
        private var counterLabel:some View {
            ZStack {
                switch runMode.kind {
                    case .stopwatch:
                        Text("\(Image.stopwatch) Stopwatch")
                    case .timer(let duration):
                        Text("\(Image.timer) \(duration.timerTitle)")
                }
            }
            .modifier(StrokeBorder())
        }
    }
    
    struct Footer:View {
        let runMode:RunMode
        
        var body: some View {
            HStack {
                TotalDurationLabel
                Spacer()
                Text("Total")
                    .foregroundStyle(.secondary)
            }
            .padding(10)
            .lineLimit(1)
            .minimumScaleFactor(0.1)
            .overlay(alignment: .top) {
                Divider().overlay {
                    Color.primary
                }
            }
        }
        
        //MARK: - LEGO
        private var TotalDurationLabel:some View {
            let value = runMode.duration.hmsh
            return Text(value).font(.title2)
        }
        
        private var showThreeDots:Bool {
            runMode.isLatest && runMode.isRunning
        }
    }
}

//#Preview {
//    RunModeCell()
//}
