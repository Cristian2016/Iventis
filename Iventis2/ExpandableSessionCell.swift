//
//  ExpandableSessionCell.swift
//  EZ
//
//  Created by Cristian Lapusan on 03.04.2025.
//

import SwiftUI

struct ExpandableSessionCell:View {
    let session:Session
    @State private var isExpanded = false
    
    var body: some View {
        SessionCell(session)
            .overlay(alignment: .trailing) {
                let show = session.isClosed && !session.bookmarked
                ChevronLabel(show, $isExpanded)
            }
            .onTapGesture {
                withAnimation {
                    isExpanded.toggle()
                }
            }
        
        RunModeList(session, show: isExpanded)
            .transition(.slide)
    }
}

extension ExpandableSessionCell {
    struct ChevronLabel:View {
        @Binding var expanded:Bool
        
        var body: some View {
            let symbol = expanded ? "chevron.down" : "chevron.right"
            
            Image(systemName: symbol)
                .contentTransition(.symbolEffect(.replace))
                .padding(.trailing)
                .foregroundStyle(.secondary)
                .padding(.trailing, 8)
        }
        
        init?(_ show:Bool, _ expanded:Binding<Bool>) {
            guard show else { return nil }
            _expanded = expanded
        }
    }
}
