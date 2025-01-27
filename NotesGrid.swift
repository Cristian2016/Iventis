//
//  NotesOverlay.swift
//  EZ
//
//  Created by Cristian Lapusan on 15.03.2025.
//

import SwiftUI
import SwiftData
import MyPackage

struct NotesGrid:View {
    @Environment(\.verticalSizeClass) private var sizeClass

    //MARK: -
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.modelContext) private var modelContext
    
    @State private var showPopover = false
    
    private var container:ModelContainer {
        modelContext.container
    }
    
    let notable:Notable
        
    private var notes:[String]
            
    private let enteredTextLimit = 9
    @Binding var enteredText:String
                
    //MARK: -
    var body: some View {
        let filteredNotes = filteredNotes
        
        ScrollView {
            if notes.isEmpty {
                EmptyView
            } else {
                if filteredNotes.isEmpty {
                    Text("Drag panel down to save.")
                        .font(.title2)
                        .padding()
                        .truncationMode(.tail)
                }
            }
            
            LazyVGrid(columns: columns) {
                ForEach(filteredNotes, id: \.self) { note in
                    NoteLabel(note)
                        .font(.title)
                        .onTapGesture {
                            viewModel.setNote(note, for: notable)
                            dismiss()
                        }
                        .onLongPressGesture {
                            UserFeedback.singleHaptic(.medium)
                            viewModel.deleteNote(note, for: notable)
                        }
                }
            }
        }
        .popover(isPresented: $showPopover) {
            let image = Image("calendarOption")
            PopoverView(content: .init(body: calendarAutosend, image: image))
        }
        .onOpenURL { url in
            if url.absoluteString.contains("calendarAutosend") {
                showPopover.toggle()
            }
        }
        .overlay(alignment: .trailing) {
            //hides the vertical lines
            Color.overlayBackground
                .frame(width: 2)
        }
        .padding(.horizontal, 6)
        .overlay(alignment: .bottom) {
            if (1...7).contains(filteredNotes.count) {
                HintView
            }
        }
    }
    
    //MARK: -
    private let calendarAutosend:LocalizedStringKey = "Automatically add events to a particular calendar instead of the default calendar. 'EZ' is the default calendar. Tap to image for further instructions on how to override the default calendar."
    
    private func NoteLabel(_ title:String) -> some View {
        Text(title)
            .frame(maxWidth: .infinity, alignment: .leading)
            .interceptsGestures()
            .overlay(alignment: .trailing) {
                Color
                    .gray
                    .frame(width: 1.0, height: 20.0)
            }
    }
    
    private var EmptyView:some View {
        Text("Enter note, then drag panel down to save. Or [add sample notes](ez://sampleBubbleNotes).")
            .lineLimit(nil)
            .font(.title3)
            .padding()
            .onOpenURL { url in
                if url.absoluteString.contains("sampleBubbleNotes") {
                    let isCounter = notable as? Bubble != nil
                    
                    Task.detached {
                        let actor = await BackgroundActor(modelContainer: container)
                        await actor.createSampleNotes(isCounter: isCounter)
                    }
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
    
    private var HintView:some View {
        VStack {
            Divider()
            
            if notable as? Bubble != nil {
                let text:LocalizedStringKey = "Long tap note to delete. [more](ez://calendarAutosend)"
                Text(text)
            } else {
                Text("Long tap note to delete.")
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .foregroundStyle(.secondary)
        .lineLimit(1)
        .font(.body)
    }
        
    //MARK: -
    private func dismiss() {
        viewModel.secretary.notesOverlay(.dismiss)
    }
    
    private var filteredNotes:[String] {
        if enteredText.isEmpty { return notes }
        
        return notes
            .filter { $0.lowercased().contains(enteredText.lowercased()) }
    }
    
    private var columns:[GridItem] {
        Array(repeating: GridItem(), count: sizeClass == .regular ? 2 : 3)
    }
        
    //enteredText is textField from parent
    init(_ notable:Notable, _ notes:[String], _ enteredText:Binding<String>) {
        self.notable = notable
        self.notes = notes
        _enteredText = enteredText
    }
}
