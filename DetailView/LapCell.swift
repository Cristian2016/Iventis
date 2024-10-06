//
//  LapCell.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 03.11.2024.
//1 notifies when bContext saves, but mainContext saves later, hence the delay

import SwiftUI
import SwiftData
import MyPackage
import CoreData

struct LapCell: View {
    @Environment(ViewModel.self) private var viewModel
    private let lap:Lap
        
    //MARK: -
    var body: some View {
        VStack(alignment: .leading) {
            if let duration = lap.duration {
                Text("\(duration.hmfs)")
            }
            
            HStack {
                Text(lap.start.time)
                
                if !lap.isClosed {
                    Text("Running")
                        .foregroundStyle(.green)
                }
                
                if let pause = lap.pause {
                    Text("-")
                    Text(pause.time)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
            .onTapGesture { showActionsOverlay() }
            .onLongPressGesture { showActionsOverlay() }
        }
    }
    
    func showActionsOverlay() {
        viewModel.secretary.actionsOverlay =
        
        MenuOverlay.ActionKind(
            kind: .lap(3),
            actions: [
                .name({  }),
                .move({  }),
                .delete(deleteLap)
            ]
        )
    }
    
    private func deleteLap() {
        UserFeedback.singleHaptic(.light)
        
        Task {@MainActor in
            //without '@MainActor in' will it run on mainQueue each time?
            await viewModel.deleteLap(lap)
        }
    }
    
    //MARK: -
    init(lap: Lap) {
        self.lap = lap
    }
}
