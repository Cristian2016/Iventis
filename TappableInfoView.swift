//
//  TappableInfoView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 26.01.2025.
//

import SwiftUI

struct TappableInfoView: View {
    @State private var lineCount:Int? = 1
    let content:Content
    
    var body: some View {
        Text(content.text)
            .lineLimit(lineCount)
            .onTapGesture {
                lineCount = lineCount == nil ? 1 : nil
            }
    }
}

extension TappableInfoView {
    struct Content {
        let text:String
        
        static let closeSession = Self.init(text: "Tap and hold on counter to close current session. Counter will stop. On next counter start, a new session will open.")
    }
}

//#Preview {
//    TappableInfoView()
//}
