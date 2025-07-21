//
//  AddNoteLabel.swift
//  EZ
//
//  Created by Cristian Lapusan on 04.04.2025.
//1 fixes animation when view disappears

import SwiftUI
import MyPackage

struct AddNoteButton: View {
    @Environment(ViewModel.self) private var viewModel
    
    private var bubble:Bubble
    private var lap:Lap
    
    private var fontColor:Color {
        bubble.color == .siri ? .primary : .white
    }
    
    //MARK: -
    var body: some View {
        let color = color
        let placeholderEventExists = bubble.latestSession?.hasEvent ?? false
        let isAddEventEnabled = !bubble.hasCalendar && !placeholderEventExists
        
        YDraggableView {
            HStack {
                Button {
                    addNote()
                } label: {
                    ZStack {
                        if let note = lap.note {
                            Text(note)
                        } else {
                            let image = "plus.circle.fill"
                            Label(lap.note ?? "Note", systemImage: image)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                Button {
                    addCalendarEvent()
                } label: {
                    Label("Event", systemImage: "calendar")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .background(.regularMaterial, in: .rect(cornerRadius: 10))
                .disabled(!isAddEventEnabled)
            }
            .buttonStyle(.borderedProminent)
            .font(.system(size: 24))
            .foregroundStyle(fontColor)
            .tint(color)
            .padding(4)
            .frame(height: 60)
            .frame(maxWidth: 360)
            .padding(4)
            .background(.regularMaterial, in: .rect(cornerRadius: 16))
            .onReceive(timer) { _ in
                withAnimation {
                    secretary.addNoteButton(.dismiss, lap: nil)
                }
            }
        } action: {
            withAnimation {
                secretary.addNoteButton(.dismiss, lap: nil)
            }
        }
        .transition(.slide)
    }
    
    //MARK: -
    private var yOffset:CGFloat {
        secretary.addNoteButton == nil ? -100 : 0.0
    }
    
    private var color:Color {
        let bubbleColor = lap.runMode?.session?.day?.bubble?.color ?? .aubergine
        return Color(bubbleColor.name)
    }
    
    private var height:CGFloat {
        let wScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        let topInset = wScene?.windows.first?.safeAreaInsets.top
        return max(50, topInset ?? 50)
    }
    
    private func addCalendarEvent() {
        if let sessionID = lap.runMode?.session?.persistentModelID {
            Task {
                //session is open, so create placeholder event
                let eventID =
                await viewModel.createPlaceholder(for: sessionID)
                lap.runMode?.session?.eventIdentifier = eventID
            }
        }
    }
    
    private func addNote() {
        secretary.notesOverlay(.show, for: lap)
        secretary.addNoteButton(.dismiss, lap: nil)
    }
    
    //MARK: -
    private let secretary = ViewModel.shared.secretary
    private let timer = Publisher(
        interval: 4.0, runLoop: .main, mode: .default).autoconnect()
    
    typealias Publisher = Timer.TimerPublisher
    
    //MARK: -
    init?(lap: Lap?) {
        guard
            let lap,
            let bubble = lap.runMode?.session?.day?.bubble else {
            return nil
        }
        
        self.lap = lap
        self.bubble = bubble
    }
}

#Preview {
    let lap = Lap()
    
    AddNoteButton(lap: lap)
        .environment(ViewModel.shared)
}
