//
//  HintView.swift
//  EZ
//
//  Created by Cristian Lapusan on 07.06.2025.
//

import SwiftUI

extension Image {
    static let zoomIn = Image(systemName: "arrow.down.left.and.arrow.up.right")
    static let zoomOut = Image(systemName: "arrow.up.right.and.arrow.down.left")
}

struct HintView: View {
    @State private var yOffset = CGFloat.zero
    @State private var expanded = false
    
    private var height:CGFloat {
        expanded ? .infinity : 200.0
    }
    
    var body: some View {
        Rectangle()
            .overlay {
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            withAnimation {
                                expanded.toggle()
                            }
                        } label: {
                            if expanded {
                                Image.zoomOut
                            } else {
                                Image.zoomIn
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 10)
                    
                    List {
                        ForEach(0..<30) { index in
                            Text("Cell \(index)")
                        }
                        .font(.title)
                    }
                    .listStyle(.plain)
                }
                .padding(.horizontal, 4)
                .padding(.vertical)
            }
            .clipShape(.rect(cornerRadius: 20))
            .frame(height: height)
            .gesture(dragGesture)
            .offset(y: yOffset)
            .padding()
            .padding(.horizontal, 4)
            .standardShadow()
    }
    
    //MARK: -
    private var dragGesture:some Gesture {
        DragGesture()
            .onChanged { value in
                withAnimation {
                    yOffset = value.translation.height
                }
            }
//            .onEnded { value in
//                withAnimation(.default.delay(3.0)) {
//                    yOffset = .zero
//                }
//            }
    }
}

#Preview {
    HintView()
}
