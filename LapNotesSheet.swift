//
//  LapNotesOverlay.swift
//  EZ
//
//  Created by Cristian Lapusan on 19.04.2025.
//

import SwiftUI
import SwiftData
import MyPackage

struct LapNotesSheet: View {
    @Environment(ViewModel.self) private var viewModel
    
    private var lap:Lap
    @Query private var lapNotes:[LapNote]
    
    private let enteredTextLimit = 12
    @State private var enteredText = ""

    @State private var show = false

    private var bubble:Bubble? {
        lap.runMode?.session?.day?.bubble
    }

    var body: some View {
        VStack {
            CapsuleTitle(.bubble(bubble))

            List {
                VStack {
                    Field

                    SaveClearButtons(show: $show) {
                        save()
                    } clearAction: {
                        clear()
                    }
                    .padding(.top, 10)
                }
                .onSubmit { save() }

                Section {
                    NotesGrid(lap, allNotes, $enteredText)
                } header: {
                    Text("Notes")
                } footer: {
                    Text("Long tap note to delete.")
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.fraction(0.62), .fraction(1.0)]) //0.61
        .presentationBackground(.ultraThinMaterial)
        .padding(.top)
        .ignoresSafeArea()
        .onChange(of: enteredText) {_, newValue in
            withAnimation {
                show = !newValue.isEmpty
            }
        }
    }

    //MARK: -
    private var Field:some View {
        TextField("Lap Note", text: $enteredText)
            .multilineTextAlignment(.center)
            .textInputAutocapitalization(.words)
            .font(.title)
            .overlay(alignment: .trailingFirstTextBaseline) {
                CharactersCounterLabel
            }
            .onChange(of: enteredText) {
                if $1.count > enteredTextLimit {
                    enteredText = String(enteredText.prefix(enteredTextLimit))
                }
            }
    }
    
    @ViewBuilder
    private var CharactersCounterLabel:some View {
        if !enteredText.isEmpty {
            Text("\(enteredTextLimit - enteredText.count)")
                .font(.system(size: 20).weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.trailing)
        }
    }
    
    //MARK: -
    private func save() {
        UserFeedback.singleHaptic(.soft)
        guard !enteredText.isEmpty else {
            return
        }

        viewModel.assignAndCreateNote(enteredText: &enteredText, to: lap)
        viewModel.secretary.notesOverlay(.dismiss) //dismiss
    }

    func clear() {
        UserFeedback.singleHaptic(.soft)
        enteredText = ""
    }

    private var sortedNotes:[LapNote] {
        let bubble = lap.runMode?.session?.day?.bubble
        
        var own = [LapNote]()
        var others = [LapNote]()
        
        lapNotes.forEach {
            $0.bubble == bubble ? own.append($0) : others.append($0)
        }
        
        return own + others
    }
    
    private var allNotes:[String] {
        sortedNotes.map { $0.note }
    }
    
    //MARK: -
    init?(_ lap:Lap?) {
        guard let lap else { return nil }
        
        self.lap = lap
    
        let sort = SortDescriptor(\LapNote.date, order: .reverse)
        let descriptor = FetchDescriptor(sortBy: [sort])
        _lapNotes = Query(descriptor, animation: .default)
    }
}

//#Preview {
//    LapNotesOverlay()
//}

//@Environment(\.showHint) var showHint
struct ShowHint:EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var showHint:Bool {
        get { self[ShowHint.self] }
        set { self[ShowHint.self] = newValue }
    }
}
