//
//  SessionList1.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 14.11.2024.
//

import SwiftUI
import SwiftData

struct SessionList1: View {
    @Environment(ViewModel.self) private var viewModel
    @State private var sessions = [Session]()
    let bubleID:PersistentIdentifier
    
    var body: some View {
        List {
            ForEach(sessions) { session in
                Rectangle()
                    .frame(width: 60, height: 60)
            }
        }
        .task {
//            sessions = await viewModel.fetchSessions(for: bubleID)
        }
    }
    
    init(bubleID:PersistentIdentifier) {
        self.bubleID = bubleID
    }
}

//#Preview {
//    SessionList1(bubleID: <#PersistentIdentifier#>)
//}
