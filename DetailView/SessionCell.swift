//
//  SessionCell.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 04.11.2024.
//

import SwiftUI
import SwiftData
import MyPackage

struct SessionCell: View {
    var session:Session
    @Environment(ViewModel.self) private var viewModel
    
    @State private var refresh = false
    
    var body: some View {
        let _ = refresh
        
        VStack(alignment: .leading) {
            Text(DateFormatter.date.string(from: session.created))
            
            if session.totalDuration != 0 {
                Text("\(session.totalDuration.hmfs)")
            }
        }
        .padding()
        .onLongPressGesture { viewModel.delete(session) }
        .onReceive(NotificationCenter.default.publisher(for: .refreshSession)) {
            
            let sessionID = $0.userInfo?["session"] as? PersistentIdentifier
            
            if sessionID == session.persistentModelID {
                refresh.toggle()
            }
        }
        .border(.primary)
    }
}

//#Preview {
//    SessionCell(session: <#Session#>)
//}
