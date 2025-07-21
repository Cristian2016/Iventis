//
//  BannerKillDot.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 23.07.2025.
//

import SwiftUI

struct BannerKillDot: View {
    @Environment(\.scenePhase) private var phase
    @State private var show = false

    var body: some View {
        let scheduledKillDate = scheduledKillDate

        VStack {
            if let scheduledKillDate {
                Text("\(scheduledKillDate.hmDay)")
                Text("Scheduled kill date")
                    .font(.caption)
            }
            if let killDate {
                Text("\(killDate.hmDay)")
                Text("Kill date")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .onTapGesture {
            Task {
                await BGManager.shared.activeRequests()
            }
        }
        .onChange(of: phase) {
            let appInactive = $1 == .inactive

            if appInactive {
                scheduleBannerKill()
            }
        }
        .opacity(show ? 1.0 : 0.01)
        .interceptsGestures()
        .onLongPressGesture {
            show.toggle()
        }
    }

    private func scheduleBannerKill() {
        guard let scheduledKillDate else {
            Task {
                await BGManager.shared.scheduleBannerKill()
            }
            return
        }

        if !scheduledKillDate.isToday {
            Task {
                await BGManager.shared.scheduleBannerKill()
            }
        }
    }

    private var scheduledKillDate:Date? {
        UserDefaults.standard.value(forKey: .Key.scheduledKillDate) as? Date
    }

    private var killDate:Date? {
        UserDefaults.standard.value(forKey: .Key.killDate) as? Date
    }
}

#Preview {
    BannerKillDot()
}

struct BannerWarning:View {
    @State private var state = ""

    var body: some View {
        VStack {
            if state == "ended" || state == "stale" {
                Image.alert
                    .padding(10)
                    .background(in: .rect(cornerRadius: 10))
                    .onTapGesture {
                        Task {
                            await LiveActivityManager.shared.killBanner()
                        }
                    }
            }
        }
        .task {
            await doStuff()
        }
    }

    private func doStuff() async {
        let am = LiveActivityManager.shared

        if let updates = am.activity?.activityStateUpdates {
            for await update in updates {
                switch update {
                    case .active: state = "active"
                    case .dismissed: state = "dismissed"
                    case .ended: state = "ended"
                    case .stale: state = "stale"
                    default: state = "unknown"
                }
            }
        }
    }
}
