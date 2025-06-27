//
//  BubbleNotesOverlay.swift
//  EZ
//
//  Created by Cristian Lapusan on 19.04.2025.
//1 show first notes specific for a bubble, then the rest

import SwiftUI
import SwiftData

struct BubbleNotesOverlay: View {
    @Environment(ViewModel.self) private var viewModel
    
    @Query private var bubbleNotes:[BubbleNote]
    
    private let enteredTextLimit = 9
    @State private var enteredText = ""
    
    private var bubble:Bubble
    
    //MARK: -
    var body: some View {
        AdaptableOverlay1(hasTextField: true) {
            VStack {
                Handle()
                CapsuleTitle(.bubble(bubble))
                Field
                    .onSubmit {
                        assignAndCreateNote()
                        viewModel.secretary.notesOverlay(.dismiss)
                    }
                
                NotesGrid(bubble, allNotes, $enteredText)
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
        TextField("Counter Note", text: $enteredText)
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
        viewModel.assignAndCreateNote(enteredText: &enteredText, to: bubble)
    }
    
    private var sortedNotes:[BubbleNote] {
        var own = [BubbleNote]()
        var others = [BubbleNote]()
        
        bubbleNotes.forEach {
            $0.bubble == bubble ? own.append($0) : others.append($0)
        }
         
        return own + others //1
    }
    
    private var allNotes:[String] {
        sortedNotes.map { $0.note }
    }
    
    //MARK: -
    init?(_ bubble:Bubble?) {
        guard let bubble else { return nil }
        
        self.bubble = bubble
    
        let sort = SortDescriptor(\BubbleNote.date, order: .reverse)
        let descriptor = FetchDescriptor(sortBy: [sort])
        _bubbleNotes = Query(descriptor, animation: .default)
    }
}

//#Preview {
//    BubbleNotesOverlay()
//}
