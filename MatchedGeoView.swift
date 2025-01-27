//
//  MatchedGeoView.swift
//  EZ Cal
//
//  Created by Cristian Lapusan on 16.06.2025.
//

import SwiftUI

struct MatchedGeoView: View {
    @State private var expanded = false
    @Namespace private var matchedGeoView
    
    var body: some View {
        ZStack {
            if expanded {
                Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
                    .matchedGeometryEffect(id: "text", in: matchedGeoView)
            } else {
                Text("Hello, World! This is very nice")
                    .matchedGeometryEffect(id: "text", in: matchedGeoView)
            }
        }
        .onTapGesture {
            withAnimation {
                expanded.toggle()
            }
        }
    }
}

#Preview {
    MatchedGeoView()
}
