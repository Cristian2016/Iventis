//
//  StartTimer.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 12.01.2025.
//⚠️  Intents eligible for in-app handling info.plist? Must I specify?

import Foundation
import AppIntents

//struct StartCounter: AppIntent {
//    static let title: LocalizedStringResource = "Start Counter"
//    
//    @Parameter(title: "Duration", requestValueDialog: "For how long?")
//    var minutes: Measurement<UnitDuration>
//    
//    func perform() async throws -> some IntentResult & ProvidesDialog {
//        /* create and start counter */
//        let seconds = minutes.converted(to: .seconds).value
//        
//        let kind = seconds == 0 ? Bubble.Kind.stopwatch : .timer(seconds)
//        let id = await ViewModel.shared.createBubble(kind, color: .siri)
//        await ViewModel.shared.startSiri(id)
//        
//        /* confirmation */
//        let dialog = id == nil ? "Please, try again!" : "Counter Started"
//                
//        return .result(dialog: .init(stringLiteral: dialog))
//    }
//}

//BubbleList.1
//struct ShortcutsProvider: AppShortcutsProvider {
//    static var appShortcuts: [AppShortcut] {
//        AppShortcut(intent: StartCounter(),
//                    phrases: [
//                        "\(.applicationName)"
//                    ],
//                    shortTitle: "Start Counter", //2
//                    systemImageName: "timer") //2
//    }
//}
