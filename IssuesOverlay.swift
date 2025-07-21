//
//  IssuesOverlay.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 30.07.2025.
//

import SwiftUI
import NotificationCenter
import ActivityKit

struct IssuesOverlay: View {
    @State private var calendarIssue = false
    @State private var notificationIssue = false
    @State private var liveActivityIssue = false

    @ViewBuilder
    private var settings:some View {
        if let settings = URL(string: UIApplication.openSettingsURLString) {
            let image = Image(systemName: "gear")
            Link("\(image) Settings", destination: settings)
        }
    }

    var body: some View {
        let allGood = !calendarIssue && !liveActivityIssue && !notificationIssue

        VStack {
            if allGood {
                HStack {
                    Text("No issues. All good!")
                    Image.roundCheckmark
                        .foregroundStyle(.green)
                }
            }

            if calendarIssue {
                Text("'Calendars' > Select 'Full Access'")
                Divider()
            }

            if notificationIssue {
                Text("'Notifications' > Select 'Allow'")
                Divider()
            }

            if liveActivityIssue {
                Text("'Live Activities' > Select 'Allow'")
                Divider()
            }

            if !allGood {
                settings
            }
        }
        .task {
            calendarIssue = !CalManager.shared.userAllows
            notificationIssue = await !notificationsAllowed
            liveActivityIssue = !ActivityAuthorizationInfo().areActivitiesEnabled
        }
    }

    nonisolated
    private var notificationsAllowed:Bool {
        get async {
            let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus

            return status == .authorized
        }
    }

    private func doStuff() {

    }
}

#Preview {
    IssuesOverlay()
}
