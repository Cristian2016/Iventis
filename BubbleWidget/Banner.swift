//
//  BubbleWidgetLiveActivity.swift
//  BubbleWidget
//
//  Created by Cristian Lapusan on 13.01.2025.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct Banner: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: BannerAttributes.self) { context in
            LockScreenBanner(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { }
                DynamicIslandExpandedRegion(.trailing) { }
                DynamicIslandExpandedRegion(.bottom) { }
            } compactLeading: {
            } compactTrailing: {
                MinimalBanner(context: context)
                    .frame(width: 60)
            } minimal: {
                Text(context.state.color)
            }
        }
    }
}
