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
    var duration: String
    
    func perform() async throws -> some IntentResult & ProvidesDialog {
        /* create and start counter */
        let seconds = TimeInterval(duration.getTotalSeconds)
        
        let kind = seconds == 0 ? Bubble.Kind.stopwatch : .timer(seconds)
        let id = await ViewModel.shared.create(kind, color: .siri)
        await ViewModel.shared.start(id)
        
        /* confirmation */
        let dialog = id == nil ? "Please, try again!" : "Counter Started"
                
        return .result(dialog: .init(stringLiteral: dialog))
    }
}

struct CounterDuration: AppEntity, Identifiable {
    var id = UUID()
    
    @Property(title: "Duration")
    var duration:Measurement<UnitDuration>
    
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "What the fuck")
    
    static let typeDisplayName:LocalizedStringResource = "Gugugu"
    var displayRepresentation:AppIntents.DisplayRepresentation {
        DisplayRepresentation(stringLiteral: "What the fuck")
    }
    
    static let defaultQuery = CounterDurationQuery()
}

struct CounterDurationQuery:EntityQuery {
    func entities(for identifiers: [CounterDuration.ID]) async throws -> [CounterDuration] {
    
        //provide a method to return a CounterDuration for an identifier
        return [CounterDuration()]
    }
}
