//
//  MatchedGeometryView.swift
//  EZ
//
//  Created by Cristian Lapusan on 05.04.2025.
//

import SwiftUI

struct MatchedGeometryView: View {
    @State private var showAlert = true
    @State private var scrollPosition:Int? = 1
    
    var body: some View {
        ScrollView {
            VStack {
                Text("Do shit")
                    .font(.system(size: 30))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue)
                    .id(1)
                
                VStack {
                    ForEach(0..<4) { index in
                        Rectangle()
                            .aspectRatio(4.0, contentMode: .fit)
                    }
                }
                .id(2)
                
                Circle()
                    .id(3)
            }
            .scrollTargetLayout()
        }
//        .overlay {
//            Text("position \(scrollPosition ?? -666)")
//                .foregroundStyle(.red)
//                .padding()
//                .background()
//        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $scrollPosition, anchor: .bottom)
        .defaultScrollAnchor(.bottom)
        .defaultScrollAnchor(.topLeading, for: .alignment)
        .padding()
//        .onChange(of: scrollPosition) { oldValue, newValue in
//            
//        }
    }
}

#Preview {
    MatchedGeometryView()
}
