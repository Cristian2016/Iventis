//
//  ContentView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//

import SwiftUI
import SwiftData

struct ViewHierarchy: View {
    @Environment(ViewModel.self) private var viewModel
    
    var body: some View {
        @Bindable var secretary = viewModel.secretary //⚠️
        
        NavigationStack(path: $secretary.path) {
            BubbleList()
                .overlay(alignment: .leading) { LeftStrip() }
        }
    }
}

#Preview {
    ViewHierarchy()
        .modelContainer(for: Bubble.self, inMemory: true)
        .environment(ViewModel.shared)
}
