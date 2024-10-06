//
//  PaletteView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//https://medium.com/@jakir/various-kind-of-grid-views-in-swiftui-a-comprehensive-guide-5650511937a0
//⚠️ 1 use this or else picker will not update, if another overlay is shown and then dismissed

import SwiftUI
import MyPackage
import SwiftData

struct PaletteOverlay: View {
    @AppStorage(.Key.bigHeaders) private var bigHeaders = true
    
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.verticalSizeClass) private var verticalClass
    @State private var selectedColor:Bubble.Color?
    
    //MARK: -
    var body: some View {
        AdaptableOverlay {
            HeaderView(content: .palette)
        } bottom: {
            ColorsGrid(colorSelection: $selectedColor)
        } dragAction: {
            viewModel.secretary.stripOverlay()
        }
        .onDisappear { selectedColor = nil }
        .overlay {
            CountersOverlay(selectedColor: $selectedColor)
        }
    }
    
    //MARK: -
    private let colums = Array(repeating: GridItem(spacing: 1), count: 5)
    
    //MARK: -
    private var layout:AnyLayout {
        let regular = verticalClass == .regular
        return regular ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
    }
    
    private var width:CGFloat {
        verticalClass == .regular ? 400 : 700
    }
    
    private func createStopwatch(with bubbleColor:Bubble.Color) {
        Task {
           let _ = await viewModel.create(.stopwatch, color: bubbleColor)
        }
        
        delayExecution(.now() + 0.2) {
            viewModel.secretary.pallete(.hide)
        }
    }
    
    init() {
        print("PaletteOverlay ", #function)
    }
}

#Preview {
    let vm:ViewModel = {
        let vm = ViewModel.shared
        vm.secretary.pallete(.show)
        return vm
    }()
    
    PaletteOverlay()
        .environment(vm)
}
 
