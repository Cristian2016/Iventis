//
//  TabView1.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 28.09.2025.
//

import SwiftUI

struct TabView1: View {
    @State private var scrollPosition = ScrollPosition(edge: .leading)

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                Circle()
                    .fill(.red)
                    .containerRelativeFrame(.horizontal)
                Circle()
                    .fill(.blue)
                    .containerRelativeFrame(.horizontal)
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition($scrollPosition)
        .contentMargins(.trailing, 20)
    }
}

#Preview {
    TabView1()
}
