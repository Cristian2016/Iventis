//
//  EmptyViewContent.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 19.11.2024.
//

import SwiftUI

struct EmptyViewContent: View {
    let content:Content
    
    var body: some View {
        VStack {
            Text(content.title)
                .font(.title2)
                .fontWeight(.bold)
            Text(content.subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
    }
    
    init(_ content:Content) {
        self.content = content
    }
}

extension EmptyViewContent {
    struct Content {
        let title:LocalizedStringKey
        let subtitle:LocalizedStringKey
        
        init(_ title: LocalizedStringKey, _ subtitle: LocalizedStringKey) {
            self.title = title
            self.subtitle = subtitle
        }
        
        nonisolated(unsafe) static let recents = Content("No Recent", "Recently used timer durations are shown here.")
    }
}
