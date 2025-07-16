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

    func scheduleBannerKill() { //1
        BGTaskScheduler.shared.cancelAllTaskRequests()

        //make sure banner kill was not scheduled already
        guard ud.value(forKey: .Key.bannerKill) == nil else {
            print("banner kill scheduled already")
            return
        }

        let request = BGAppRefreshTaskRequest(identifier: .backgroundTask)
        request.earliestBeginDate = .now.addingTimeInterval(4 * 3600)

        ud.set(request.earliestBeginDate, forKey: .Key.bannerKill)

        //save scheduledBannerKillDate
        ud.set(
            request.earliestBeginDate, forKey: .Key.bannerKill
        )

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch let error {
            print("couldn't schedule background task \(error)")
        }
    }
}
