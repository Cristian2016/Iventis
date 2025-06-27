//
//  StartTimer.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 12.01.2025.
//⚠️  Intents eligible for in-app handling info.plist? Must I specify?

import Foundation
import AppIntents

struct StartCounter: AppIntent {
    static let title: LocalizedStringResource = "Start Counter"
    
    @Parameter(title: "Duration", requestValueDialog: "For how long?")
    var minutes: Measurement<UnitDuration>
    
//    static var parameterSummary: some ParameterSummary {
//        Summary("Count \(\.$minutes)") {
//           
//        }
//    }
        
    //allows the intent to always run, even on a locked device.
    static let authenticationPolicy = IntentAuthenticationPolicy.alwaysAllowed
    
    private func convert(_ unit:Measurement<UnitDuration>) -> String {
        let formatter = MeasurementFormatter()
        formatter.unitOptions = .providedUnit
        formatter.unitStyle = .medium
        return formatter.string(from: unit)
    }

    ///ask ViewModel to create and start counter
    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let seconds = minutes.converted(to: .seconds).value

        let info = ["startCounter":seconds]
        center.post(name: .startCounter, object: nil, userInfo: info)

        let dialog = convert(minutes)

        return .result(dialog: .init(stringLiteral: dialog))
    }

    private let center = NotificationCenter.default
}

//BubbleList.1
struct ShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: StartCounter(),
                    phrases: [
                        "\(.applicationName)"
                    ],
                    shortTitle: "Start Counter", //2
                    systemImageName: "timer") //2
    }
}

extension NSNotification.Name {
    static let startCounter = NSNotification.Name("startCounter")
}

