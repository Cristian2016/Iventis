//
//  OneLinerHintLabel.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 27.10.2024.
//

import SwiftUI

struct OneLinerLabel: View {
    let content:Content
    @State private var switchLine = false
    
    var body: some View {
        ZStack {
            if switchLine {
                Text(content.firstLine)
                    .transition(.push(from: .top).combined(with: .opacity).combined(with: .scale))
                    .preference(key: SomeKey.self, value: true)
            } else {
                Text(content.second)
                    .transition(.push(from: .top).combined(with: .opacity).combined(with: .scale))
            }
        }
        .onPreferenceChange(SomeKey.self) { _ in
            print("preference changed")
        }
    }
}

extension OneLinerLabel {
    struct Content {
        let firstLine:String
        let second:String
    }
    
    struct SomeKey:PreferenceKey {
        nonisolated(unsafe) static var defaultValue = false
        static func reduce(value: inout Bool, nextValue: () -> Bool) {
            
        }
    }
}

#Preview {
    OneLinerLabel(content: .init(firstLine: "Show All", second: "Pull Down"))
}
