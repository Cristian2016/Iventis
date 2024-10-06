//
//  CancelLabel.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 21.01.2025.
//

import SwiftUI

struct CancelLabel: View {
    var body: some View {
        Label("Cancel", systemImage: "xmark.circle")
            .padding(6)
            .font(.system(size: 24, weight: .medium))
            .background(.quaternary, in: .capsule)
            .allowsHitTesting(false)
    }
}

#Preview {
    CancelLabel()
}
