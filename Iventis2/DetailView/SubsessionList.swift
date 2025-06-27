//
//  LapList.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 03.11.2024.
//1 make a section expandable :)

import SwiftUI
import MyPackage
import SwiftData

///BottomCells swipe horizontally! each BottomCell contains a list that swipes vertically. The list contains PairCells
struct RunModeList: View {
    @Environment(ViewModel.self) private var viewModel
    
    let session:Session
    @Query private var runModes:[RunMode]
        
    var body: some View {
        let currentRunMode = session.latestRunMode
        let archivedRunModes = runModes.filter { $0.isArchived }
        
        VStack {
            if let currentRunMode, !archivedRunModes.contains(currentRunMode) {
                RunModeCell(runMode: currentRunMode)
            }
            
            ForEach(archivedRunModes) {
                RunModeCell(runMode: $0)
            }
        }
    }
    
    //MARK: - Init
    init?(_ session:Session?, show:Bool) {
        guard let session, show else { return nil }
        
        self.session = session
        
        let id = session.persistentModelID
        
        let predicate = #Predicate<RunMode> {
            $0.session?.persistentModelID == id
            && !$0.markedForDeletion
        }
        
        let sort = SortDescriptor(\RunMode.created, order: .reverse)
        
        let descriptor = FetchDescriptor<RunMode>(predicate: predicate, sortBy: [sort])
        
        _runModes = Query(descriptor, animation: .default)
    }
}
