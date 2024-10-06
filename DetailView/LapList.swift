//
//  LapList.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 03.11.2024.
//

import SwiftUI
import MyPackage
import SwiftData

///BottomCells swipe horizontally! each BottomCell contains a list that swipes vertically. The list contains PairCells
struct LapList: View {
    @Query private var laps:[Lap]
    
    var body: some View {
        List {
            if !(laps.first?.session?.isClosed ?? true) {
                TappableInfoView(content: .closeSession)
            }
            
            Section {
                ForEach(laps) {
                    LapCell(lap: $0)
                }
            } header: {
                Text("Laps \(laps.count)")
            }
        }
    }
    
    init(_ session:Session) {
        let id = session.persistentModelID
        let predicate = #Predicate<Lap> { $0.session?.persistentModelID == id }
        let sort = SortDescriptor(\Lap.start, order: .reverse)
        let descriptor = FetchDescriptor<Lap>(predicate: predicate, sortBy: [sort])
        
        _laps = Query(descriptor, animation: .default)
    }
}
