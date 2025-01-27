//
//  StartDelayCell.swift
//  EZ
//
//  Created by Cristian Lapusan on 03.03.2025.
//

import SwiftUI

struct StartDelayCell: View {
    let startDelayLap:StartDelayLap
    
    var body: some View {
        VStack(alignment: .leading) {
            if let duration = startDelayLap.duration {
                Text("\(duration.hmsh)")
            }
            
            HStack {
                Text(startDelayLap.start.hms)
                
                if let end = startDelayLap.end {
                    Text("-")
                    Text(end.hms)
                }
            }
        }
    }
}

#Preview {
    let bubble = Bubble(.stopwatch, .red)
    let session = StartDelay(duration: 20, bubble: bubble)
    let sdLap = StartDelayLap(session)
    
    StartDelayCell(startDelayLap: sdLap)
}
