//
//  SwiftUIView11.swift
//  EZ
//
//  Created by Cristian Lapusan on 06.06.2025.
//

import SwiftUI

struct SwiftUIView11: View {
    @State private var age:Double = 0
    
    //MARK: -
    var body: some View {
        VStack {
            TextField("Enter Age", value: $age, formatter: formatter)
                .font(.largeTitle)
                .background(.regularMaterial, in: .rect(cornerRadius: 10))
                .padding()
            
            Text(age, format: .number
                .precision(.fractionLength(2))
                .locale(.init(identifier: "en_US"))
            )
        }
    }
    
    //MARK: -
    private var formatter:NumberFormatter {
        let formatter = NumberFormatter()
        formatter.locale = .init(identifier: "en_US")
        return formatter
    }
}

#Preview {
    SwiftUIView11()
}
