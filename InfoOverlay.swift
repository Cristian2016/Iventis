//
//  InfoOverlay.swift
//  EZ
//
//  Created by Cristian Lapusan on 10.05.2025.
//

import SwiftUI

struct InfoOverlay: View {
    @State private var show = false
    
    var body: some View {
        let image = show ? "info.circle.fill" : "info.circle"
        Image(systemName: image)
            .onTapGesture {
                show.toggle()
            }
    }
}

#Preview {
    InfoOverlay()
}
