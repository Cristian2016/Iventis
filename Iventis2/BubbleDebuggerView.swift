//
//  BubbleDebuggerView.swift
//  EZ
//
//  Created by Cristian Lapusan on 24.03.2025.
//

import SwiftUI

struct BubbleDebuggerView: View {
    //⚠️ use var bubble instead?
    var bubble:Bubble
    
    var body: some View {
        ScrollView {
            let ee2 = bubble.startDelay?.estimatedEnd?.timeDecimal ?? "Nothing"
            
            VStack(alignment: .leading) {
                Text("estimated ends: \(ee2)")
                if let isLatestLapClosed = bubble.latestLap?.isClosed {
                    let text = isLatestLapClosed ? "Yes" : "No"
                    Text("Latest Lap closed: \(text)")
                }
                Text("Initial \(bubble.initialClock.hms) | Current \(bubble.currentClock.hms)")
                Text("Days: \(bubble.dayCount)")
                Text("Sessions: \(bubble.sessionCount)")
                Text("RunModes: \(runModeCount)")
                Text("Laps: \(lapCount)")
                Text("Latest Day: \(bubble.latestDay?.string ?? "Pula")")
                Text("Current RunMode: \(bubble.latestRunMode?.duration.hms ?? "Pula")")
            }
        }
        .padding(10)
        .background(.black)
        .foregroundStyle(.red)
    }
    
    private var runModeCount:Int {
        var runModes = 0
        bubble.days?.forEach({ $0.sessions?.forEach({ runModes += $0.runModeCount }) })
        return runModes
    }
    
    private var lapCount:Int {
        var lapCount = 0
        bubble.days?.forEach({ $0.sessions?.forEach({ lapCount += $0.lapCount }) })
        return lapCount
    }
}

#Preview {
    BubbleDebuggerView(bubble: ViewModel.Preview.bubble)
}
