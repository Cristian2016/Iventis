//
//  Library.swift
//  Iventis 1
//
//  Created by Cristian Lapusan on 07.04.2024.
//🎓 Learn time and duration formatters
// https://nilcoalescing.com/blog/DurationAndTimeFormatStyle/
// https://m-mois.medium.com/formatting-time-intervals-and-durations-in-swift-6aace4347373

//https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/DataFormatting/Articles/dfDateFormatting10_4.html

import SwiftUI
import MyPackage
import Foundation
import CloudKit
import SwiftData

extension String {
    static let closeSession = "end"
    static let closedSession = "Ended"
    static let openSession = "Active"
}

extension String {
    func commonItems(with string2:String) -> Set<String> {
        let splits1 = Set(self.split(separator: " ").map({ $0.lowercased() }))
        let splits2 = Set(string2.split(separator: " ").map({ $0.lowercased() }))
        
        let commonItems = splits1.intersection(splits2)
        
        return commonItems
    }
    
    static let appGroupName = "group.com.Iventis2"
    
    static let appGroup = "group.com.9Y4P937TQP.Iventis"
    static let cloudKitContainerIdentifier = "iCloud.com.Iventis1"
    
    ///AppStorage keys
    struct Storage {
        static let firstEverBubbleCreated = "firstEverBubbleCreated13"
        
        static let showActiveSessionLabel = "showActiveSessionLabel"
        
        static let showLapTimes = "showLapTimes1"
        static let shortStartDate = "shortSessionStartDate1"
        static let showDebugger = "showDebugger1"
        
        static let showPlusButton = "showPlusButton"
        
        static let showSessionStartDate = "showSessionDate1"
        static let showSessionEndDate = "showSessionEndDate"
        
        static let useDarkPanels = "useDarkPanels"
    }
}

extension Int {
    var string:String {
        String(self)
    }
}

struct StrokeBorder:ViewModifier {
    private let kind:ShapeKind
    private let style:HierarchicalShapeStyle
    
    func body(content: Content) -> some View {
        content
            .font(.title2)
            .padding(.init(top: 2, leading: 2, bottom: 2, trailing: 6))
            .background {
                switch kind {
                    case .capsule:
                        Capsule()
                            .strokeBorder(style)
                    case .rect:
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(style)
                    default:
                        Circle()
                            .strokeBorder(style)
                }
            }
    }
    
    init(_ kind:ShapeKind = .capsule, style:HierarchicalShapeStyle = .tertiary) {
        self.kind = kind
        self.style = style
    }
    
    enum ShapeKind {
        case circle
        case capsule
        case rect
    }
}

typealias Device = UIDevice

extension UserDefaults {
    nonisolated(unsafe) static let shared = UserDefaults(suiteName: .appGroupName)!
}

extension Double {
    ///ex: 8:16:32 no hundredths. all is rounded up. BubbleCell.components
    var hMS:HMS {
        let roundedTime = Int(self.rounded())

        let hr = roundedTime/3600 /* hours count */
        let remainder = roundedTime - hr*3600
        let min = remainder/60 /* min count */
        let sec = remainder - min*60
        
        return .init(hr: hr, min: min, sec: sec)
    }
    
    ///ex: 12:23:48
    struct HMS {
        let hr:Int
        let min:Int
        let sec:Int
    }
    
    ///ex: 12:23:48.45
    struct HMSh {
        let hr:Int
        let min:Int
        let sec:Int
        let hundredths:Int
    }
}

extension EnvironmentValues {
    @Entry var dismiss:(() -> ())? //used to dismiss Palette
}

public extension TimeInterval {
    //converts currentClock to time components to display
    var components:Components {
        if self == 0 { return .zeroAll }
        
        let decimalValue = Int(self) //used to compute hr. min, sec
        var fractionalValue = Int(((self - TimeInterval(decimalValue)) * 100).rounded())
        
        var addedToSec = 0
        if fractionalValue == 100 {
            fractionalValue = 0
            addedToSec = 1
        }
        
        //how many full hours
        let hr = decimalValue/3600
        
        //hours remaining
        let hrRemaining = decimalValue%3600
        
        //how many full minutes
        var min = hrRemaining/60
        
        //remaining
        var sec = hrRemaining%60 + addedToSec
        if sec == 60 {
            sec = 0
            min += 1
        }
        
        return Components(hr: hr, min: min, sec: sec, hundredths: fractionalValue)
    }
    
    var hundredths:Int {
        Int(((self - TimeInterval(Int(self))) * 100).rounded())
    }
    
    ///time components: Hr/Min/Sec/Hundredths converted to String
    var componentsAsString:ComponentsAsString {
        if self == 0 { return .zeroAll }
        
        let components = components
        
        let hundredths = String(format: "%.2d", components.hundredths)
        return ComponentsAsString(hr: String(components.hr),
                                  min: String(components.min),
                                  sec: String(components.sec),
                                  hundredths: hundredths)
    }
    
    var widget:String {
        let components = self.componentsAsString
        
        let hr = (components.hr != "0") ? components.hr + ":" : ""
        let min = (components.min != "0") ? components.min + ":" : (hr > "0") ? "00:" : "0:"
        let sec = components.sec != "0" ? components.sec : "00"
        return hr + min + sec
    }
    
    var widgetFormat:String {
        //minutes 0 if no hours, 00 if there are hours
        let components = self.components
        
        let hr = components.hr != 0 ? String(components.hr) + ":" : ""
        let min = (components.min != 0) ? String(format: "%.2d", components.min)  + ":" : "00:"
        let sec = String(format: "%.2d", components.sec)
        return hr + min + sec
    }
    
    var hmsh:String {
        let components = self.componentsAsString
        
        let hr = (components.hr != "0") ? components.hr + "h" : ""
        let min = (components.min != "0") ? components.min + "m" : ""
        let hundredths = components.hundredths
        let sec = components.sec + "." + hundredths + "s"
        let secResult = sec == "0.00s" ?  "" : sec
        
        var result = hr + " " + min + " " + secResult
        result.trimWhiteSpaceAtTheBeginning()
        result.trimWhiteSpaceAtTheEnd()
        return result
    }
    
    //Does not show hundredths or zero seconds e.g. 10.00s -> 10s
    var timerTitle:String {
        let components = self.componentsAsString
        
        let hr = (components.hr != "0") ? components.hr + "h" : ""
        let min = (components.min != "0") ? components.min + "m" : ""
        let sec = components.sec != "0" ? components.sec + "s" : ""
        var result = hr + " " + min + " " + sec
//        result.trimWhiteSpaceAtTheBeginning()
        result.removeWhiteSpaceAtBothEnds()
        return result
    }
    
    ///time components: hr, min, sec, hundredths (displayed by the bubble)
    struct Components {
        let hr:Int
        let min:Int
        let sec:Int
        let hundredths:Int
        
        nonisolated(unsafe) static let zeroAll = Components(hr: 0, min: 0, sec: 0, hundredths: 0)
    }
    
    ///time components: hr, min, sec, hundredths (displayed by the bubble). e.g. "12 hr 34 min 25 sec"
    struct ComponentsAsString:Encodable, Decodable, Equatable {
        let hr:String
        let min:String
        let sec:String
        let hundredths:String
        
        nonisolated(unsafe) static let zeroAll = ComponentsAsString(hr: "0", min: "0", sec: "0", hundredths: "00")
    }
}

extension Date {
    func isSameDay(as date:Date?) -> Bool {
        guard let date else { return false }
        
        let calendar = Calendar(identifier: .gregorian)
        let comp1 = calendar.dateComponents([.dayOfYear, .year], from: self)
        let comp2 = calendar.dateComponents([.dayOfYear, .year], from: date)
        
        return (comp1.dayOfYear == comp2.dayOfYear) && (comp1.year == comp2.year)
    }
    
    ///ex:  Tue, 15 Feb. 22
    var day: String {
        let dateFormatter = DateFormatter()
        
        dateFormatter.locale = Locale(identifier: "us_US")
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "E, d MMM. yy"
        
        return dateFormatter.string(from: self)
    }
    
    var sDay: String {
        let dateFormatter = DateFormatter()
        
        dateFormatter.locale = Locale(identifier: "us_US")
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "d MMM. yy"
        
        return dateFormatter.string(from: self)
    }
    
    var monthYear: String {
        let dateFormatter = DateFormatter()
        
        dateFormatter.locale = Locale(identifier: "us_US")
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "MMM. yy"
        
        return dateFormatter.string(from: self)
    }
    
    var monthYearDay: String {
        let dateFormatter = DateFormatter()
        
        dateFormatter.locale = Locale(identifier: "us_US")
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "MMM. d yyyy"
        
        return dateFormatter.string(from: self)
    }
    
    var hms: String {
        let dateFormatter = DateFormatter()
        
        dateFormatter.locale = Locale.current
        dateFormatter.calendar = Calendar.current
        dateFormatter.timeStyle = .medium
        
        dateFormatter.amSymbol = "am"
        dateFormatter.pmSymbol = "pm"
        
        return dateFormatter.string(from: self)
    }
    
    var hm: String {
        let dateFormatter = DateFormatter()
        
        dateFormatter.locale = Locale.current
        dateFormatter.calendar = Calendar.current
        dateFormatter.dateFormat = "HH:mm"
        
        //"hh:mm" 03:44 even if 13:44
        
        dateFormatter.amSymbol = "am"
        dateFormatter.pmSymbol = "pm"
        
        return dateFormatter.string(from: self)
    }
    
    var timeDecimal: String {
        let dateFormatter = DateFormatter()
        
        dateFormatter.locale = Locale.current
        dateFormatter.calendar = Calendar.current
        dateFormatter.dateFormat = "h:mm:ss.SSSS"
        
        dateFormatter.amSymbol = "am"
        dateFormatter.pmSymbol = "pm"
        
        return dateFormatter.string(from: self)
    }
    
    //shortDay
    static let shortDayFormatter:DateFormatter = {
        let dateFormatter = DateFormatter()
        
        dateFormatter.locale = Locale(identifier: "us_US")
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "E d"
        
        return dateFormatter
    }()
    
    var shortDay: String {
        return Self.shortDayFormatter.string(from: self)
    }
    
    var shortDayVertical:String {
        let splits = shortDay.split(separator: " ")
        return "\(splits.first ?? "x")\n\(splits.last ?? "x")"
    }
}

struct DefaultSettings {
    nonisolated(unsafe) static var hideOrdinary = false
}

extension DispatchTime {
    static func seconds(_ value: Double) -> DispatchTime {
        let milliSeconds = Int(1000 * value)
        return DispatchTime.now().advanced(by: .milliseconds(milliSeconds))
    }
}

extension UserDefaults {
    static func generateRank() -> Int {
        let userDefaults = UserDefaults(suiteName: .appGroupName)!
        var rank = userDefaults.integer(forKey: UserDefaults.Key.rank)
        defer {
            rank += 1
            userDefaults.set(rank, forKey: UserDefaults.Key.rank)
        }
        return rank
    }
    
    static func resetRankGenerator(to value:Int) {
        let userDefaults = UserDefaults(suiteName: String.appGroupName)!
        userDefaults.set(value, forKey: UserDefaults.Key.rank)
    }
}

extension URL {
    static let watchTutorial = URL(string: "https://mtohr7.webwave.dev")
    
    static let calendar = URL(string: "ical://")
}


extension View {
    func swipeToClear(_ action: @escaping () -> ()) -> some View {
        self.modifier(SwipeGestureModifier(action: action))
    }
}

struct SwipeGestureModifier:ViewModifier {
    var action: () -> ()
    
    func body(content: Content) -> some View {
        content
            .gesture(DragGesture()
                .onEnded {
                    if abs($0.translation.width) > 40 {
                        UserFeedback.singleHaptic(.heavy)
                        action()
                    }
                })
    }
}

extension LocalizedStringKey:@retroactive Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine("")
    }
}

public extension UIDevice {
    static let isIPad = UIDevice.current.userInterfaceIdiom == .pad
}


extension CharacterSet {
    static let allDigits = CharacterSet(charactersIn: "0123456789*")
}

extension Color {
    static func bubbleColor(for colorEnum:Bubble.Color) -> Color {
        Color(colorEnum.rawValue + "1")
    }
    
    static func bubbleColor(for colorName:String) -> Bubble.Color {
        .init(rawValue: colorName) ?? .mint
    }
}

struct StandarShadow : ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: .black.opacity(0.22), radius: 3, x: 2, y:2)
    }
}

struct StandarShadow2 : ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: .black.opacity(0.3), radius: 1, x: 1, y:1)
    }
}

struct StandarShadow1 : ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: .black.opacity(0.15), radius: 2, x: 2, y:2)
    }
}

extension URL {
    static let myEmail = URL(string: "mailto:flexCount@icloud.com")
}

extension View {
    func standardShadow() -> some View {
        self.modifier(StandarShadow())
    }
    
    func disableAnimation() -> some View {
        self.transaction { $0.animation = nil }
    }
}

extension Notification {
    nonisolated(unsafe) static let bannerRankChanged = Notification(name: .bannerRankChanged)
}

extension NSNotification.Name {
    static let createPlaceholderEvent = Self(rawValue: "createPlaceholderEvent")
}

extension Notification.Name {
    static let refresLap = Notification.Name("refresLap")
    
    static let signalTimer = NSNotification.Name("signalTimer")
    static let killTimer = Notification.Name("killTimer")
    static let createTimer = Notification.Name("createTimer")
    static let editTimerDuration = Notification.Name("editTimerDuration")
    
    static let lapCellUpdate = Notification.Name("lapCellUpdate")
    
    //live activity banner
    static let setActivity = Notification.Name("setActivity")
    
    static let bannerRankChanged = Notification.Name("bannerRankChanged")
    
    static let closeSession = Notification.Name("closeSession")
    static let toggleBubbleLiveActivity = Notification.Name("toggleBubble")
}

struct Storagekey {
    static let cloudDurationsAvailable = "cloudDurationsAvailable"
    
    static let firstAppLaunchEver = "firstAppLaunchEver"
    static let registeredForRemoteNotifications = "registeredForRemoteNotifications"
    
    static let timerHistoryExists = "timerHistoryExists"
    static let controlFirstTime = "controlFirstTime"
    static let showEachTimeCaffeinatedHint = "showEachTimeCaffeinatedHint"
    static let assistUser = "assistUser"
    static let showHintLabel = "showHintLabel"
    static let hasUserDeletedBubbleNote = "hasUserDeletedBubbleNote"
    static let hasUserDeletedLapNote = "hasUserDeletedLapNote"
    static let hasUserDeletedRecent = "hasUserDeletedRecent"
    static let showUserAssist = "hasUserDeletedLapNote"
    static let showPinnedOnly = "showPinnedOnly"
    static let userFavoritedOnce = "userFavoritedOnce"
    static let windowSize = "windowSize"
    
    private init() {}
}

public extension Image {
    static let active = Image("active")
    static let arrowDown = Image(systemName: "arrow.down")
    
    static let syncOFF = Image("syncOFF")
    static let syncON = Image("syncON")
    
    static let tap = Image(systemName:"hand.tap")
    static let longPress = Image(systemName:"target")
    static let leftSwipe = Image(systemName:"arrow.left")
    static let rightSwipe = Image(systemName:"arrow.right")
    static let scrollToTop = Image(systemName: "arrow.up.and.down.text.horizontal")
    static let info = Image(systemName: "info.circle")
    static let alert = Image(systemName: "exclamationmark.triangle")
    static let checkmark = Image(systemName: "checkmark")
    static let timer = Image(systemName: "timer")
    static let stopwatch = Image(systemName: "stopwatch")
    static let more = Image(systemName: "ellipsis.circle.fill")
    static let reset = Image(systemName: "arrow.uturn.backward")
    static let xmark = Image(systemName: "xmark")
    static let lightbulb = Image(systemName: "lightbulb.fill")
    
    static let change = Image(systemName: "arrow.left.arrow.right.square")
    
    static let device = Image(systemName: "iphone.radiowaves.left.and.right")
    static let clock = Image(systemName: "clock")
    
    static let one = Image(systemName: "1.circle.fill")
    static let two = Image(systemName: "2.circle.fill")
    static let three = Image(systemName: "3.circle.fill")
    
    static let closedLock = Image(systemName: "lock")
    static let openLock = Image(systemName: "lock.open")
    
    static let help = Image(systemName: "questionmark.circle")
    
    static let plus = Image(systemName: "plus")
    
    // MARK: - Info Assetsok
    static let dpv = Image("DurationPicker")
    static let moreOptionsView = Image("MoreOptions")
    
    static let star = Image(systemName: "star.fill")
    static let run = Image(systemName: "figure.run")
    
    static let canSleep = Image("allowedToSleep")
    static let noSleep = Image("noSleep1")
    
    static let chevron = Image(systemName: "chevron.compact.down")
    
    static let forwardChevron = Image(systemName: "chevron.forward")
    static let downChevron = Image(systemName: "chevron.down")
}

