//
//  AnimatableDisplay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 14.10.2024.
//

import SwiftUI

struct AnimatableDisplay: View {
    @State var digits = [3, 4, 5, 6]
    
    var body: some View {
        Button("Remove digit") {
            withAnimation {
                if digits.isEmpty {
                    digits = [4, 5, 6, 7]
                } else {
//                   let index = digits.first {
//                        digits.randomElement()! == $0
//                    }
//                    digits.remove(at: index!)
                    digits.remove(at: digits.indices.randomElement()!)
                }
            }
        }
        
        HStack {
            ForEach(digits, id:\.self) { digit in
                Color.white
                    .overlay {
                        Text("\(digit)")
                            .foregroundStyle(.black)
                            .font(.system(size: 80))
                    }
                    .transition(.move(edge: .bottom).combined(with: .scale(0.3)))
            }
        }
        .aspectRatio(1.4, contentMode: .fit)
        .padding()
    }
}

#Preview {
    AnimatableDisplay()
}
