//
//  ClosedSessionImage.swift
//  EZ
//
//  Created by Cristian Lapusan on 31.03.2025.
//

import SwiftUI
import MyPackage

struct ClosedSessionImage: View {
    private let colors:[UIColor] = [ #colorLiteral(red: 0.2549019754, green: 0.2745098174, blue: 0.3019607961, alpha: 1), #colorLiteral(red: 0.501960814, green: 0.501960814, blue: 0.501960814, alpha: 1), #colorLiteral(red: 1, green: 1, blue: 1, alpha: 1) ]
    
    var body: some View {
        ZStack {
            ForEach(0..<3) { index in
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(colors[index]))
                    .overlay(alignment: .trailing) {
                        Image("chevron.right")
                            .foregroundStyle(.secondary)
                            .overlay(alignment: .trailing) {
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.gray)
                                    .padding(.trailing)
                                    .font(.system(size: 20))
                            }
                    }
                    .frame(height: 50)
                    .offset(x: CGFloat(index * 14), y: CGFloat(index) * 14)
            }
        }
        .offset(x: -(3 * 14)/3, y: -(3 * 14)/3)
        .padding()
        .padding(.bottom, 10)
        .compositingGroup()
        .standardShadow()
    }
}

#Preview {
    ClosedSessionImage()
}
