//
//  BubbleWidgetLiveActivity.swift
//  BubbleWidget
//
//  Created by Cristian Lapusan on 13.01.2025.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct BannerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

///Live Activity Banner
struct Banner: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: BannerAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension BannerAttributes {
    fileprivate static var preview: BannerAttributes {
        BannerAttributes(name: "Bubble")
    }
}

extension BannerAttributes.ContentState {
    fileprivate static var smiley: BannerAttributes.ContentState {
        BannerAttributes.ContentState(emoji: "😀")
    }
    
    fileprivate static var starEyes: BannerAttributes.ContentState {
        BannerAttributes.ContentState(emoji: "🤩")
    }
}

#Preview("Notification", as: .content, using: BannerAttributes.preview) {
   Banner()
} contentStates: {
    BannerAttributes.ContentState.smiley
    BannerAttributes.ContentState.starEyes
}
