//
//  LineOne.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 13.07.2025.
//

import SwiftUI

struct LineOneView: View {
    var body: some View {
        VStack(spacing: -2) {
            Image(systemName: "1.circle.fill")
                .font(.system(size: 30))
            Rectangle()
                .frame(width: 1, height: 50)
            Circle()
                .frame(width: 10)
        }
        .foregroundColor(.primary)
    }
}

struct LineTwoView: View {
    var body: some View {
        VStack(spacing: -2) {
            Circle()
                .frame(width: 10)
            Rectangle()
                .frame(width: 1, height: 50)
            Image(systemName: "2.circle.fill")
                .font(.system(size: 30))
        }
        .foregroundColor(.primary)
    }
}
