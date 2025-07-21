//
//  BackgroundTaskManager.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 19.07.2025.
//

import Foundation
import BackgroundTasks

final actor BGManager {
    private let ud = UserDefaults.standard

    var scheduledKillDate:Date? {
        get {
            ud.value(forKey: .Key.scheduledKillDate) as? Date
        }

        set {
            ud.setValue(newValue, forKey: .Key.scheduledKillDate)
        }
    }

    var killDate:Date? {
        get {
            ud.value(forKey: .Key.killDate) as? Date
        }

        set {
            ud.set(newValue, forKey: .Key.killDate)
        }
    }

    func saveKillDate() {
        BGTaskScheduler.shared.cancelAllTaskRequests()
        killDate = .now
    }

    func scheduleBannerKill() {
        BGTaskScheduler.shared.cancelAllTaskRequests()
        scheduledKillDate = nil

        let request = BGAppRefreshTaskRequest(identifier: .backgroundTask)
        request.earliestBeginDate = .now.addingTimeInterval(6 * 3600)

        let request1 = BGAppRefreshTaskRequest(identifier: .backgroundTask)
        request1.earliestBeginDate = .now.addingTimeInterval(6.5 * 3600)

        do {
            try BGTaskScheduler.shared.submit(request)
            try BGTaskScheduler.shared.submit(request1)
            scheduledKillDate = request.earliestBeginDate
        } catch let error {
            print("couldn't schedule background task \(error)")
        }
    }

    nonisolated
    func activeRequests() async {
        let requests = await BGTaskScheduler.shared.pendingTaskRequests()
        print("active requests \(requests.count)")
    }

    //MARK: -
    static let shared = BGManager()

    private init() { }
}
