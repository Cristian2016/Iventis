//
//  DetailViewTwoTabs.swift
//  EZ
//
//  Created by Cristian Lapusan on 07.05.2025.
//

import SwiftUI

struct DetailViewTabs: View {
    @AppStorage(.Key.showInfo) private var showInfo = true

    @State private var selectedTab = "Content"
    @Binding var needlePosition:Int
    
    var bubble:Bubble
    
    //MARK: -
    var body: some View {
        VStack {
            DayList(showDayList, for: bubble, $needlePosition)
            
            VStack {
                if isDayListEmpty {
                    VStack {
                        SessionList.UpNextBanner(for: bubble)
                    }
                    .padding(.top)
                    .padding(.horizontal, 6)
                }
                
                DayTabs(for: bubble, $needlePosition)
                Spacer()
            }
            .background(.listBackground)
        }
        .overlay(alignment: .bottomTrailing) {
            CalendarToggle(bubble)
        }
    }
    
    //MARK: -
    private var isDayListEmpty:Bool {
        bubble.days?.isEmpty ?? false
    }
    
    private var showDayList:Bool {
        !(bubble.days?.isEmpty ?? true)
    }
    
    private var SettingsView:some View {
        VStack {
            @Bindable var bubb = bubble
            
            Form {
                Section {
                    Toggle(isOn: $bubb.hasCalendar) {
                        let image = bubble.hasCalendar ? "calendar" : "calendar"
                        Label("Eventify", image: image)
                    }
                } footer: {
                    Text("Save sessions as calendar events.")
                        .font(.body)
                }
                .sectionActions {
                    
                }
            }
            .font(.title2)
        }
        .containerRelativeFrame(.horizontal)
    }
    
    private func removeAllSessionMoveHistory() {
        try? bubble.modelContext?.delete(model: SessionMove.self)
        try? bubble.modelContext?.save()
    }
}

//#Preview {
//    DetailViewTwoTabs()
//}
