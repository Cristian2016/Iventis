//
//  ClosedSessionHeader.swift
//  EZ
//
//  Created by Cristian Lapusan on 07.05.2025.
//

import SwiftUI
import MyPackage

extension SessionList {
    struct ClosedSessionsHeader:View {
        @Environment(ViewModel.self) private var viewModel
        @State private var showHint = false
        
        private var bubble:Bubble
        private let sessions:[Session]
        
        private var HeaderButton:some View {
            SectionTitle
                .tint(.primary)
                .padding(.horizontal, 10)
                .font(.body)
        }
        
        var body: some View {
            HeaderButton
                .frame(maxWidth: .infinity, alignment: .leading)
                .onTapGesture {
                    withAnimation {
                        showHint.toggle()
                    }
                }
        }
        
        //MARK: -
        private var sectionTitle:String {
            let closedSessionsCount = sessions.filter { $0.isClosed }.count
            
            let title = "\(String.closedSession.uppercased()) SESSIONS"
            
            if closedSessionsCount == 1 || sessions.isEmpty {
                return title
            }
            
            return totalDuration == 0 ?
            title : totalDuration.hms
        }
        
        @State private var showMoreInfo = false
        
        private var SectionTitle:some View {
            VStack(alignment: .leading) {
                HStack {
                    let color = bubble.hasCalendar ? Color.green : .blue
                    let image = bubble.hasCalendar ? "arrow.trianglehead.2.clockwise.rotate.90.circle.fill" :
                    "arrow.trianglehead.2.clockwise.rotate.90.circle"
                    
                    Image(systemName: image)
                        .foregroundStyle(color)
                    Text(sectionTitle)
                    
//                    Button {
//                        withAnimation {
//                            showMoreInfo.toggle()
//                        }
//                    } label: {
//                        Label("more", systemImage: "info")
//                            .labelStyle(.titleOnly)
//                    }
//                    .font(.body)
//                    .tint(.blue)
                }
                
                if showMoreInfo {
                    let text = bubble.hasCalendar ? "Saves" : "Tap to save"
                    Text("\(text) finished sessions as calendar events. To finish a session, long tap the counter.")
                        .font(.body)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .interceptsGestures()
            .onTapGesture {
                UserFeedback.singleHaptic(.rigid)
                bubble.hasCalendar.toggle()
                
                let content = bubble.hasCalendar ? CircleConfirmationLabel.Content.calendarEnabled : .calendarDisabled
                
                viewModel.secretary.confirmation(show: content)
                try? bubble.modelContext?.save()
            }
        }
        
        private var totalDuration: TimeInterval {
            sessions.reduce(0.0) { $0 + $1.duration }
        }
        
        //MARK: -
        init(bubble: Bubble, day:Day?) {
            self.bubble = bubble
            self.sessions = day?.sessions?.filter { $0.isClosed } ?? []
        }
    }
}
