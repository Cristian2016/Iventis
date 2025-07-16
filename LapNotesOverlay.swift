//
//  LapNotesOverlay.swift
//  EZ
//
//  Created by Cristian Lapusan on 19.04.2025.
//

import SwiftUI
import SwiftData

struct LapNotesOverlay: View {
    @Environment(ViewModel.self) private var viewModel
    
    private var lap:Lap
    @Query private var lapNotes:[LapNote]
    
    private let enteredTextLimit = 12
    @State private var enteredText = ""

    private var bubble:Bubble? {
        lap.runMode?.session?.day?.bubble
    }

    var body: some View {
        AdaptableOverlay1(hasTextField: true) {
            VStack {
                Handle()
                CapsuleTitle(.bubble(bubble))
                Field
                    .onSubmit {
                        assignAndCreateNote()
                        viewModel.secretary.notesOverlay(.dismiss) //dismiss
                    }
                
                NotesGrid(lap, allNotes, $enteredText)
            }
            .frame(maxHeight: 350)
        } bottom: {
            
        } dragAction: {
            viewModel.secretary.notesOverlay(.dismiss) //dismiss
        }
        .onDisappear {
            if viewModel.secretary.userTappedBackground {
                viewModel.secretary.userTappedBackground.toggle()
                return
            }
            
            assignAndCreateNote()
        }
        .padding(.vertical)
    }
    
    //MARK: -
    private var Field:some View {
        TextField("Lap Note", text: $enteredText)
            .multilineTextAlignment(.center)
            .textInputAutocapitalization(.words)
            .padding(10)
            .font(.title)
            .background(.regularMaterial, in: .rect(cornerRadius: 10))
            .overlay(.quaternary, in: .rect(cornerRadius: 10).stroke())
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
    private func assignAndCreateNote() {
        viewModel.assignAndCreateNote(enteredText: &enteredText, to: lap)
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
