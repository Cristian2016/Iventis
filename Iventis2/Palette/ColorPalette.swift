//
//  ColorsGrid.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 07.11.2024.
//

import SwiftUI
import MyPackage

struct ColorPalette: View {
    @Binding var selectedColor:Bubble.Color?
    
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(ViewModel.self) private var viewModel
    
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }

    private let columns = 3
    private let rows = 9
    private let height = CGFloat(50)
        
    //MARK: -
    var body: some View {
        ScrollView {
            Grid(horizontalSpacing: 1, verticalSpacing: 1) {
                ForEach(0..<rows, id: \.self) { columnIndex in
                    GridRow {
                        ForEach(0..<columns, id: \.self) { rowIndex in
                            let index = columns * columnIndex + rowIndex
                            let bubbleColor = Bubble.Color.allCases[index]
                            let color = Color(bubbleColor.name)
                            
                            Button {
                                if selectedColor != bubbleColor {
                                    selectedColor = bubbleColor
                                }
                            } label: {
                                color
                                    .overlay {
                                        if selectedColor == bubbleColor {
                                            checkmark
                                        }
                                    }
                            }
                        }
                        .frame(height: height)
                    }
                }
            }
            .clipShape(.rect(cornerRadius: 14))
        }
        .clipShape(ContainerRelativeShape())
        .refreshable {
            viewModel.secretary.stripOverlay()
        }
    }
    
    //MARK: -
    private var checkmark:some View {
        // Text(selectedColor!.displayName)
        // .foregroundStyle(.white)
        Image.checkmark
            .foregroundStyle(selectedColor?.fontColor ?? .white)
            .font(.overlayCheckmark)
    }
}

extension ColorPalette {
    enum Kind {
        case dark, pastel
    }
}

#Preview {
    ColorPalette(selectedColor: .constant(.red))
}
