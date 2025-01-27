//
//  HintView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 07.10.2024.
//

import SwiftUI

struct Handle:View {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    var body: some View {
        if verticalSizeClass == .regular {
            Capsule()
                .fill(.tertiary)
                .frame(width: 40, height: 6)
        }
    }
}

struct HeaderView: View {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var titleSize:CGFloat = 30
    @State private var subtitleSize:CGFloat = 22
    
    private let content:Content
    
    var body: some View {
        VStack {
            if let title = content.title {
                Text(title)
                    .font(.system(size: titleSize, weight: .bold))
            }
            
            if let subtitle = content.subtitle {
                Text(subtitle)
                    .font(.system(size: subtitleSize))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .interceptsGestures()
        .onChange(of: dynamicTypeSize) {_, new in
            let largerSize = new >= .accessibility1
            
            titleSize = largerSize ? 40 : 30
            subtitleSize = largerSize ? 30 : 22
        }
        .onAppear {
            let largerSize = dynamicTypeSize >= .accessibility1
            
            guard largerSize else { return }
            
            let title:CGFloat = largerSize ? 40 : 30
            let subtitle:CGFloat = largerSize ? 30 : 22
            
            titleSize = title
            subtitleSize = subtitle
        }
    }
    
    private var isLargerSize:Bool { dynamicTypeSize >= .accessibility1 }
    
    init(content: Content) {
        self.content = content
    }
}

extension HeaderView {
    struct Content {
        var title:LocalizedStringKey?
        var subtitle:LocalizedStringKey?
        
        init(_ title: LocalizedStringKey? = nil, _ subtitle: LocalizedStringKey? = nil) {
            self.title = title
            self.subtitle = subtitle
        }
        
        //short version: Tap, or long press
        nonisolated(unsafe) static let palette = Content("Counter", "Choose color.")
        
        nonisolated(unsafe) static let bannerRankBubble = Content("\(Image.lockScreen) Lock Screen", "Show counter on lock screen.")
        
        nonisolated(unsafe) static let durationPicker1 = Content("Timer Duration")
        
        static func editTimer(with duration:String) -> Content {
            Content("Edit", "\(duration) timer.")
        }
        
        nonisolated(unsafe) static let editStopwatch = Content("Edit", "Convert stopwatch into timer.")
        
        nonisolated(unsafe) static let moveSession = Content("Move Session", "to another counter.")
        
        static func moveSessionTo(_ targetBubble:String?) -> HeaderView.Content {
            Content("Move Session", "to '\(targetBubble ?? "No Name")' counter.")
        }
    }
}

//#Preview {
//    HintView()
//}
