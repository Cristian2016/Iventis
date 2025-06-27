//
//  StartCounter1.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 10.07.2025.
//

import Foundation
import AppIntents

//For example, if your app needs a small number of fixed common countdown durations, like 5 minutes, 15 minutes, 30 minutes, and 60 minutes, those could be your enum values.

//enum CounterKind : AppEnum {
//    case stopwatch
//    case fiveMinutes
//    case fifteenMinutes
//    case thirtyMinutes
//    case sixtyMinutes
//
//    var rawValue: TimeInterval {
//        switch self {
//            case .stopwatch: 0
//            case .fiveMinutes: 5
//            case .fifteenMinutes: 15
//            case .thirtyMinutes: 30
//            case .sixtyMinutes: 60
//        }
//    }
//
//    init?(rawValue: TimeInterval) {
//        guard rawValue >= 0 else {
//            return nil
//        }
//
////        if rawValue == 0 {
////            CounterKind.stopwatch
////        } else {
////            CounterKind.stopwatch
////        }
//
//    }
//
//    static let typeDisplayRepresentation: TypeDisplayRepresentation = .init(stringLiteral: "Some Value")
//
//    static let caseDisplayRepresentations: [CounterKind : DisplayRepresentation] = [
//        .stopwatch : .init(stringLiteral: "Stopwatch"),
//        .fiveMinutes : .init(stringLiteral: "5 minutes"),
//        .fifteenMinutes : .init(stringLiteral: "15 minutes"),
//        .thirtyMinutes : .init(stringLiteral: "30 minutes"),
//        .sixtyMinutes : .init(stringLiteral: "60 minutes")
//    ]
//
//    static let allCases: [CounterKind] = [.stopwatch, .fiveMinutes, .fifteenMinutes, .thirtyMinutes, .sixtyMinutes]
//}
