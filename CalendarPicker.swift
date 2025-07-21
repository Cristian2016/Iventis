//
//  CalendarList.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 31.07.2025.
// status: https://developer.apple.com/documentation/eventkit/ekauthorizationstatus

import SwiftUI
import EventKit

struct CalendarPicker: View {
    private var bubble:Bubble
    @State private var selection:EKCalendar?
    @State private var defaultCal:EKCalendar?

    @State private var redraw = false

    private let manager = CalManager.shared

    private var calendars:[EKCalendar] {
        Array(manager.allCalendars)
    }

    var body: some View {
        let _ = redraw

        ZStack {
            if !hasIssue {
                Picker("Default Calendar", selection: $selection) {
                    ForEach(calendars, id: \.self) { calendar in
                        Text(calendar.title).tag(calendar)
                    }
                } currentValueLabel: {
                    Text(selection?.title ?? "Choose Default")
                        .font(.largeTitle)
                }
                .pickerStyle(.menu)
                .onChange(of: selection) {
                    bubble.matchingCalID = $1?.calendarIdentifier
                    try? bubble.modelContext?.save()
                }
            } else {
                if showAuthorizeButton {
                    AuthorizeButton
                } else {
                    Alert()
                }
            }
        }
        .padding(4)
        .background(.overlayOriginal, in: .capsule)
    }

    private var hasIssue:Bool {
        manager.serviceStatus == .notDetermined ||
        manager.serviceStatus == .writeOnly ||
        manager.serviceStatus == .denied
    } //status

    private var showAuthorizeButton:Bool {
        manager.serviceStatus == .notDetermined
    }

    private var AuthorizeButton:some View {
        Button {
            Task {
                let userAllows = await manager.requestUserPermission()

                if userAllows {
                    let defaultCal = manager.defaultCalendar

                    self.defaultCal = defaultCal
                    self.selection = defaultCal
                } else {
                    redraw.toggle()
                }
            }
        } label: {
            Label("Authorize Calendar", systemImage: "calendar")
                .labelStyle(.titleOnly)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
    }

    init(bubble:Bubble) {
        let defaultCal = manager.defaultCalendar
        let selection =  manager.cal(for: bubble.matchingCalID) ?? defaultCal

        self.bubble = bubble
        _selection = State(initialValue: selection)
        _defaultCal = State(initialValue: defaultCal)
    }
}

extension CalendarPicker {
    struct Alert:View {
        @State private var showPopover = false

        var body: some View {
            Image.alert
                .padding(.horizontal)
                .onTapGesture {
                    withAnimation {
                        showPopover.toggle()
                    }
                }
                .popover(isPresented: $showPopover) {
                    let text:LocalizedStringKey = "Calendar permission needed: Go to [settings](ez://settings). 'Calendars' > Select 'Full Access'"

                    PopoverView(content: .init(body: text))
                }
                .onOpenURL { url in
                    if url.absoluteString.contains("settings") {
                        if let settings = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(settings)
                        }
                    }
                }
        }
    }
}

//#Preview {
//    CalendarMenu()
//}
