//
//  BannerView.swift
//  EZ
//
//  Created by Cristian Lapusan on 09.03.2025.
//

import SwiftUI
import WidgetKit

struct DynamicCapsule:View {
    var body: some View {
        Color.darkGreen
            .clipShape(.capsule)
            .frame(width: 6)
            .padding([.top, .bottom, .leading], 8)
    }
}

struct MinimalBanner: View {
    let context: ActivityViewContext<BannerAttributes>
    @Environment(\.colorScheme) private var colorScheme
    
    private func timestamp(_ date:Date) -> Int {
        let calendar = Calendar.current
        let calComponents = calendar.dateComponents([.hour, .minute, .second, .nanosecond], from: Date())
        return calComponents.nanosecond!
    }
    
    var body: some View {
        display
    }
    
    @ViewBuilder
    private var display:some View {
        if context.state.isTimerDone {
            Text("Done!")
        } else {
            let interval = context.state.interval
            
            if context.state.isRunning {
                let date = Date.now.addingTimeInterval(interval)
                
                if context.state.isTimer {
                    Text(timerInterval: .now...date,
                         pauseTime: nil,
                         countsDown: true,
                         showsHours: true
                    )
                } else {
                    Text(date, style: .timer)
                }
            } else {
                Text(.seconds(interval),
                     format: .time(pattern: pattern(for: Int(interval)))
                )
            }
        }
    }
    
    private func pattern(for value:Int) -> Duration.TimeFormatStyle.Pattern {
        if value >= 3600 { return .hourMinuteSecond }
        else { return .minuteSecond}
    }
    
    init(context: ActivityViewContext<BannerAttributes>) {
        self.context = context
    }
}

struct LockScreenBanner: View {
    let context: ActivityViewContext<BannerAttributes>
    @Environment(\.colorScheme) private var colorScheme
    
    private func timestamp(_ date:Date) -> Int {
        let calendar = Calendar.current
        let calComponents = calendar.dateComponents([.hour, .minute, .second, .nanosecond], from: Date())
        return calComponents.nanosecond!
    }
    
    var fontColor:Color {
        if context.state.name == "Siri" {
            return colorScheme == .light ? .black : .white
        } else {
            return .white
        }
    }
    
    var body: some View {
        let color = Color(context.state.color)
        
        HStack {
            if context.state.isRunning { DynamicCapsule() }
            
            HStack(alignment: .lastTextBaseline) {
                display
                    .background(color)
                    .font(.system(size: 50, design: .rounded))
                
                Spacer()
            }
            .padding()
            .background(background)
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .fill(.white)
                    .frame(width: 4, height: 8)
                    .offset(y: 42)
            }
            .overlay(alignment: .leading) {
                HStack {
                    Button(intent: ToggleBubbleIntent()) {
                        Color.clear
                            .contentShape(.rect)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    
                    Color.clear
                        .frame(maxWidth: .infinity)
                }
            }
            .overlay(alignment: .trailingFirstTextBaseline) {
                title
                    .frame(alignment: .trailing)
                    .font(.system(size: 25, weight: .medium))
                    .padding(.trailing)
            }
            .foregroundStyle(fontColor)
        }
        .padding(4)
    }
    
    @ViewBuilder
    private var title:some View {
        if context.state.isTimer {
            Text(context.state.initialClock.hms)
        } else {
            Text("Stopwatch")
        }
    }
    
    private var StartDelayButton:some View {
        let value = String(format: "%.0f", context.state.delay!)
        
        return Button(intent: StartDelayIntent(startDelay: context.state.delay)) {
            Text("Delay \(value)")
        }
        .font(.system(size: 40))
        .buttonStyle(.plain)
        .padding()
        .background(in: .rect(cornerRadius: 10))
        .padding(.leading)
    }
        
    private var background:some View {
        ContainerRelativeShape()
            .fill(Color(context.state.color))
        //            .strokeBorder(.tertiary, lineWidth: 2)
    }
    
    @ViewBuilder
    private var display:some View {
        if context.state.isTimerDone {
            Text("Done!")
        } else {
            let interval = context.state.interval
            
            if context.state.isRunning {
                let date = Date.now.addingTimeInterval(interval)
                
                if context.state.isTimer {
                    Text(timerInterval: .now...date,
                         pauseTime: nil,
                         countsDown: true,
                         showsHours: true
                    )
                } else {
                    Text(date, style: .timer)
                }
            } else {
                Text(.seconds(interval),
                     format: .time(pattern: pattern(for: Int(interval)))
                )
            }
        }
    }
    
    private func pattern(for value:Int) -> Duration.TimeFormatStyle.Pattern {
        if value >= 3600 { return .hourMinuteSecond }
        else { return .minuteSecond}
    }
    
    struct Modifier:ViewModifier {
        func body(content: Content) -> some View {
            content
                .foregroundStyle(.white)
                .fontDesign(.rounded)
                .padding([.top, .bottom], 10)
                .padding(.leading)
                .font(.system(size: 50))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
        }
    }
    
    init(context: ActivityViewContext<BannerAttributes>) {
        self.context = context
    }
}

extension TimeInterval {
    ///hour minutes and seconds. Duration ex: 10h 30m 34s. Rounds seconds too
    var hms: String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = .abbreviated
        let rounded = self.rounded()
        return formatter.string(from: rounded) ?? ""
    }
}

extension BannerAttributes {
    fileprivate static var preview: BannerAttributes {
        BannerAttributes(description: "Recent Bubble")
    }
}

extension BannerAttributes.ContentState {
    fileprivate static var smiley: BannerAttributes.ContentState {
        .init(color: "red1",
              initialClock: 0.0,
              currentClock: 0.0,
              isTimer: false,
              delay: 12,
              isRunning: true,
              sessionClosed: false,
              interval: 0.0
        )
     }
}

#Preview("Notification", as: .content, using: BannerAttributes.preview) {
    Banner()
} contentStates: {
    BannerAttributes.ContentState.smiley
}
