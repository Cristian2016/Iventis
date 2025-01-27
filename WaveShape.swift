//
//  WaveShape.swift
//  EZ
//
//  Created by Cristian Lapusan on 15.04.2025.
//

import SwiftUI

struct ActiveImage:View {
    var body: some View {
        WaveShape()
            .stroke(lineWidth: 2)
            .fill(.green)
            .frame(width: 30, height: 30)
            .padding(2)
            .background(.secondary, in: .circle.stroke())
    }
}

struct SmallActiveImage:View {
    var body: some View {
        WaveShape()
            .stroke(lineWidth: 2)
            .frame(width: 18, height: 18)
            .padding(2)
            .background(.secondary, in: .circle.stroke())
    }
}

struct WaveShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let waveHeight: CGFloat = rect.height / 5
        let wavelength = rect.width / 2
        
        path.move(to: CGPoint(x: 0, y: rect.midY))
        
        for x in stride(from: 0, through: rect.width, by: 1) {
            let relativeX = x / wavelength
            let y = rect.midY + sin(relativeX * .pi * 2) * waveHeight
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        return path
    }
}

#Preview {
    ActiveImage()
}
