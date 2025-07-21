//
//  BubbleNotesOverlay.swift
//  EZ
//
//  Created by Cristian Lapusan on 19.04.2025.
//1 show first notes specific for a bubble, then the rest

import SwiftUI
import SwiftData
import MyPackage

struct BubbleNotesSheet: View {
    @Environment(ViewModel.self) private var viewModel
    
    @Query private var bubbleNotes:[BubbleNote]
    
    private let enteredTextLimit = 9
    @State private var enteredText = ""

    @State private var show = false

    private var bubble:Bubble
    
    //MARK: -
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
                .onSubmit {
                    save()
                }

                Section {
                    NotesGrid(bubble, allNotes, $enteredText)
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
        .onChange(of: enteredText) { _, newValue in
            withAnimation {
                show = !newValue.isEmpty
            }
        }
    }

    //MARK: -
    private var Field:some View {
        TextField("Counter Note", text: $enteredText)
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
        guard !enteredText.isEmpty else { return }

        viewModel.assignAndCreateNote(enteredText: &enteredText, to: bubble)

        viewModel.secretary.notesOverlay(.dismiss)
    }

    func clear() {
        UserFeedback.singleHaptic(.soft)
        enteredText = ""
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
