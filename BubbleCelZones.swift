//
//  BubbleCelZones.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 05.07.2025.
//

import SwiftUI

struct BubbleCelZones: View {
    private let colors = [Color.yellow.mix(with: .white, by: 0.4), .black, .mint.mix(with: .white, by: 0.5)]
    
    var body: some View {
        VStack(alignment: .leading) {
            Rectangle()
                .fill(colors[2])
                .frame(height: 130)
                .overlay(alignment: .leading) {
                    HStack(spacing: 0) {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(colors[0])
                            .frame(width: 200)
                            .padding(10)
                    }
                }
                .overlay(alignment: .trailing) {
                    Rectangle()
                        .fill(colors[1])
                        .frame(width: 10)
                        .padding(10)
                }
                .padding(.vertical)
            
            HStack {
                Circle()
                    .fill(colors[1])
                    .frame(width: 10)
                Text("Long tap to edit lock screen")
            }
            .padding(.leading)
            
            HStack {
                Circle()
                    .fill(colors[0])
                    .frame(width: 10)
                Text("Long tap to end active session. Tap to toggle counter")
            }
            .padding(.leading)
            
            HStack {
                Circle()
                    .fill(colors[2])
                    .frame(width: 10)
                Text("Long tap to add counter note. Tap to show detail")
            }
            .padding(.leading)
        }
    }
}

#Preview {
    BubbleCelZones()
}
