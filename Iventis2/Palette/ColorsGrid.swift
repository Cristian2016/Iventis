//
//  ColorsGrid.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 07.11.2024.
//

import SwiftUI
import MyPackage

struct ColorsGrid: View {
    @Environment(\.verticalSizeClass) private var verticalClass
    @Environment(ViewModel.self) private var viewModel

    private let columns = 3
    private let rows = 9
    private let height = CGFloat(54)
    
    var kind = Kind.dark
    
    @Binding var colorSelection:Bubble.Color?
    
    var body: some View {
        ScrollView {
            Grid(horizontalSpacing: 1, verticalSpacing: 1) {
                ForEach(0..<rows, id: \.self) { columnIndex in
                    GridRow {
                        ForEach(0..<columns, id: \.self) { rowIndex in
                            let index = columns * columnIndex + rowIndex
                            let bubbleColor = Bubble.Color.allCases[index]
                            let color = Color(bubbleColor.name)
                            
                            color
                                .onTapGesture {
                                    if colorSelection != bubbleColor {
                                        UserFeedback.singleHaptic(.light)
                                        colorSelection = bubbleColor
                                    }
                                }
                                .overlay {
                                    if colorSelection == bubbleColor {
                                        checkmark
                                    }
                                }
                        }
                        .frame(height: height)
                    }
                }
            }
        }
        .refreshable {
            viewModel.secretary.pallete(.hide)
        }
    }
    
    private var checkmark:some View {
        Image.checkmark
            .foregroundStyle(.white)
            .font(.overlayCheckmark)
    }
}

extension ColorsGrid {
    enum Kind {
        case dark, pastel
    }
}

#Preview {
    ColorsGrid(colorSelection: .constant(.red))
}
