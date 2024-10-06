//
//  BubbleCell1.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 08.11.2024.
//

import SwiftUI

struct BubbleCell1: View {
    
    var body: some View {
        Capsule()
            .fill(.red)
            .strokeBorder(.white, lineWidth: 20)
            .aspectRatio(1.5, contentMode: .fit)
            .padding()
    }
}

#Preview {
    BubbleCell1()
}
