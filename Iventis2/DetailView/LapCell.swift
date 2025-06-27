//
//  LapCell.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 03.11.2024.
//1 notifies when bContext saves, but mainContext saves later, hence the delay

import SwiftUI
import SwiftData
import MyPackage
import CoreData

struct LapCell: View {
    typealias Publisher = Timer.TimerPublisher
    
    @AppStorage(.Storage.showLapTimes) private var showLapTimes = true
    @Environment(ViewModel.self) private var viewModel
    private let lap:Lap
    
    @State private var showNoteDeleteHint = false
    private let publisher
    = Publisher(interval: 5, runLoop: .main, mode:.default).autoconnect()
    
    //MARK: -
    var body: some View {
        if !lap.markedForDeletion {
            VStack(alignment: .leading) {
                HStack {
                    DurationLabel(lap: lap)
                    Spacer()
                    AddNote_FakeButton
                }
                TimeLabel
            }
            .padding(10)
            .lineLimit(1)
            .minimumScaleFactor(0.1)
            .background(.listSectionBackground)
            .overlay(alignment: .bottom) { Separator }
            .interceptsGestures()
            .onTapGesture { showNoteOverlay() }
            .contextMenu { ContextMenu }
            .overlay(alignment: .topTrailing) {
                NoteLabel(lap.note, lap: lap)
                    .padding([.top, .trailing], 10)
                    .onTapGesture {
                        withAnimation {
                            showNoteDeleteHint.toggle()
                        }
                    }
                    .popover(isPresented: $showNoteDeleteHint) {
                        NoteDeleteHint
                    }
            }
            .font(.title2)
        }
    }
    
    //MARK: -
    private var NoteDeleteHint: some View {
        Text("Long tap note to delete.")
            .font(.body)
            .padding()
            .presentationCompactAdaptation(.popover)
            .fixedSize(horizontal: false, vertical: true)
    }
    
    private var ContextMenu:some View {
        Section {
            Button {
                showNoteOverlay()
            } label: {
                let text = lap.hasNote ? "Replace Note" : "Note"
                
                Label(text, systemImage: "plus")
            }
            
            Divider()
            
            Button(role: .destructive) {
                Task {
                    await viewModel.delete(lap: lap)
                }
            } label: {
                Label("Delete Lap", systemImage: "xmark")
            }
        } header: {
            Text("Lap")
        }
    }
    
    @ViewBuilder
    private var Separator:some View {
        if (lap.runMode?.lapCount ?? 0) > 1 && lap.isClosed {
            Divider()
        } else if !lap.isClosed && lap.runMode?.lapCount != 1 {
            Divider().overlay(.primary)
        }
    }
    
    @ViewBuilder
    private var AddNote_FakeButton:some View {
        if !lap.hasNote && !lap.isClosed {
            HStack {
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(.blue)
                Text("Note")
            }
            .font(.callout)
        }
    }
    
    @ViewBuilder
    private var TimeLabel:some View {
        if showLapTimes {
            HStack { //start and pause labels
                Text(lap.start.hm)
                PauseLabel
            }
            .foregroundStyle(.secondary)
            .font(.subheadline)
            .fontDesign(.monospaced)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    @ViewBuilder
    private var PauseLabel:some View {
        if let pause = lap.pause {
            Text("-")
            
            let pause = isSameDay ? pause.hm : pause.hm + " " + "(\(pause.day))"
            Text(pause)
        }
    }
    
    //MARK: -
    private var isSameDay:Bool {
        lap.pause?.isSameDay(as: lap.runMode?.session?.day?.date) ?? false
    }
    
    private func showNoteOverlay() {
        viewModel.secretary.notesOverlay(.show, for: lap)
    }
        
    //MARK: -
    init?(lap: Lap?) {
        guard let lap else { return nil }
        self.lap = lap
    }
}

extension LapCell {
    struct DurationLabel:View {
        private var lap:Lap
        private let durationAsString:String
        
        var body: some View {
            if lap.isClosed {
                Text(durationAsString)
            } else {
                let value = lap.runMode?.session?.day?.bubble?.updater.smallDisplay
                
                //2 versions, 2 or 3 labels
                ViewThatFits(in: .horizontal) {
                    Text("\(value ?? "Error") Running...") //Elapsed
                        .foregroundStyle(.green)
                    
                    HStack {
                        Text("\(value ?? "Error")")
                    }
                }
            }
        }
        
        init(lap: Lap) {
            self.lap = lap
            self.durationAsString = lap.duration?.hmsh ?? ""
        }
    }
    
    struct NoteLabel:View {
        @Environment(ViewModel.self) private var viewModel
        
        let note:String
        let lap:Lap
        
        var body: some View {
            Text(note)
                .onLongPressGesture {
                    UserFeedback.singleHaptic(.medium)
                    viewModel.removeNote(for: lap)
                }
        }
        
        init?(_ note:String?, lap:Lap) {
            guard let note else { return nil }
            
            self.lap = lap
            self.note = note
        }
    }
}

#Preview {
    let lap = Lap()
    LapCell(lap: lap)
}
