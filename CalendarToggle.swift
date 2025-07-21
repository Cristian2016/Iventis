//
//  TestView12.swift
//  EZ
//
//  Created by Cristian Lapusan on 30.05.2025.
//

import SwiftUI
import MyPackage

struct CalendarToggle: View {
    @State private var showAlert = false //each time the user touches the toggle
    private var bubble:Bubble

    @State private var alertText:String?
    @State private var expanded = true
    @AppStorage(.Storage.calMenuExpanded) private var calMenuExpanded = true

    @State private var showPopover = false

    //MARK: -
    var body: some View {
        XYDraggableView {
            HStack {
                if expanded {
                    CalendarPicker(bubble: bubble)
                }

                CheckMarkButton
                    .onLongPressGesture {
                        toggleCal()
                    }
            }
            .padding(4)
            .background {
                Capsule()
                    .glassEffect(.clear, in: .capsule)
                    .environment(\.colorScheme, .dark)
            }
            .alert(alertText ?? "Pula", isPresented: $showAlert) {
                Button(role: .cancel) {

                } label: {
                    Text("OK")
                }
            }
            .onChange(of: expanded) { _, newValue in
                withAnimation {
                    calMenuExpanded = newValue
                }
            }
        }
        .padding()
        .padding(.bottom)
        .onAppear {
            expanded = calMenuExpanded
        }
    }

    //MARK: -
    private var CheckMarkButton:some View {
        Image(image)
            .font(.largeTitle)
            .fontWeight(.medium)
            .foregroundStyle(color)
            .onTapGesture {
                withAnimation {
                    showPopover.toggle()
                }
            }
            .popover(isPresented: $showPopover) {
                HStack {
                    Button {
                        toggleCal()
                    } label: {
                        let text = bubble.hasCalendar ? "OFF" : "ON"
                        Text("Auto-Cal \(text)")
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)

                    Button {
                        withAnimation {
                            expanded.toggle()
                            showPopover = false
                        }
                    } label: {
                        let title = expanded ? "Collapse" : "Expand"
                        let image = expanded ? "arrow.up.forward.and.arrow.down.backward" : "arrow.down.left.and.arrow.up.right"

                        Label(title, systemImage: image)
                            .labelStyle(.iconOnly)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                }
                .font(.title2)
                .padding()
                .presentationCompactAdaptation(.popover)
            }
    }

    private var content:PopoverView.Content {
        bubble.hasCalendar ? .calendarToggleON : .calendarToggleOFF
    }

    private func toggleCal() {
        UserFeedback.singleHaptic(.medium)

        withAnimation {
            bubble.hasCalendar.toggle()
        }
        try? bubble.modelContext?.save()

        if bubble.hasCalendar {
            alertText = "Ended sessions will be automatically saved as calendar events."
        } else {
            alertText = "Automatic saving of ended sessions as calendar events is disabled."
        }
        showAlert.toggle()
    }

    private var color:Color {
        bubble.hasCalendar ? .green : .secondary
    }

    private var image:String {
        bubble.hasCalendar ? "calendar.enabled" : "calendar.disabled"
    }

    //MARK: -
    init(_ bubble:Bubble) {
        self.bubble = bubble
    }
}

#Preview {
    let bubble = Bubble(.stopwatch, .red)
    CalendarToggle(bubble)
        .environment(ViewModel.shared)
}
   
