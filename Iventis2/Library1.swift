//
//  Library.swift
//  Iventis 1
//
//  Created by Cristian Lapusan on 07.04.2024.
//🎓 Learn time and duration formatters
// https://nilcoalescing.com/blog/DurationAndTimeFormatStyle/
// https://m-mois.medium.com/formatting-time-intervals-and-durations-in-swift-6aace4347373

import SwiftUI
import MyPackage
import Foundation
import CloudKit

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
        let min = hrRemaining/60
        
        //remaining
        let sec = hrRemaining%60 + addedToSec
        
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
    
    var timeComponentsAbreviatedString:String {
        let components = self.componentsAsString
        
        let hr = (components.hr != "0") ? components.hr + "h" : ""
        let min = (components.min != "0") ? components.min + "m" : ""
        let hundredths = components.hundredths
        let sec = components.sec + "." + hundredths + "s"
        let secResult = sec == "0.00s" ?  "" : sec
        
        var result = hr + " " + min + " " + secResult
        result.trimWhiteSpaceAtTheBeginning()
        return result
    }
    
    //Does not show hundredths or zero seconds e.g. 10.00s -> 10s
    var timerTitle:String {
        let components = self.componentsAsString
        
        let hr = (components.hr != "0") ? components.hr + "h" : ""
        let min = (components.min != "0") ? components.min + "m" : ""
        let sec = components.sec != "0" ? components.sec + "s" : ""
        var result = hr + " " + min + " " + sec
        result.trimWhiteSpaceAtTheBeginning()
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
    ///ex:  Tue, 15 Feb. 22
    var day: String {
        let dateFormatter = DateFormatter()
        
        dateFormatter.locale = Locale(identifier: "us_US")
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "E, d MMM. yy"
        
        return dateFormatter.string(from: self)
    }
    
    var time: String {
        let dateFormatter = DateFormatter()
        
        dateFormatter.locale = Locale.current
        dateFormatter.calendar = Calendar.current
        dateFormatter.timeStyle = .medium
        
        dateFormatter.amSymbol = "am"
        dateFormatter.pmSymbol = "pm"
        
        return dateFormatter.string(from: self)
    }
    
    var shortDay: String {
        let dateFormatter = DateFormatter()
        
        dateFormatter.locale = Locale(identifier: "us_US")
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "E d"
        
        return dateFormatter.string(from: self)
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

//used for CloudKit, just to avoid any mistakes
extension String {
    static let appGroupName = "group.com.Iventis2"
}

extension URL {
    static let watchTutorial = URL(string: "https://youtube.com/shorts/6w0wyOZqB4Q?feature=share")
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

extension String {
    static let appGroup = "group.com.9Y4P937TQP.Iventis"
    static let cloudKitContainerIdentifier = "iCloud.com.Iventis1"
}

extension Color {
    static func bubbleColor(for colorEnum:Bubble.Color) -> Color {
        Color(colorEnum.rawValue + "1")
    }
    
    static func bubbleColor(for colorName:String) -> Bubble.Color {
        .init(rawValue: colorName) ?? .aqua
    }
}

struct StandarShadow : ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: .black.opacity(0.22), radius: 3, x: 2, y:2)
    }
}

extension View {
    func standardShadow() -> some View {
        self.modifier(StandarShadow())
    }
}

extension Notification.Name {
    static let refreshSession = NSNotification.Name("refreshSession")
    
    static let signalTimer = NSNotification.Name("signalTimer")
    static let killTimer = Notification.Name("killTimer")
    static let createTimer = Notification.Name("createTimer")
    static let editTimerDuration = Notification.Name("editTimerDuration")
    
    static let lapCellUpdate = Notification.Name("lapCellUpdate")
    
    //live activity banner
    static let setActivity = Notification.Name("setActivity")
    
    static let bannerRankChanged = Notification.Name("bannerRankChanged")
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
    static let tap = Image(systemName:"hand.tap")
    static let longPress = Image(systemName:"target")
    static let leftSwipe = Image(systemName:"arrow.left")
    static let rightSwipe = Image(systemName:"arrow.right")
    static let scrollToTop = Image(systemName: "arrow.up.and.down.text.horizontal")
    static let info = Image(systemName: "info.circle.fill")
    static let alert = Image(systemName: "exclamationmark.triangle.fill")
    static let roundCheckmark = Image(systemName: "checkmark.circle.fill")
    static let timer = Image(systemName: "timer")
    static let stopwatch = Image(systemName: "stopwatch")
    static let more = Image(systemName: "ellipsis.circle.fill")
    static let reset = Image(systemName: "arrow.counterclockwise")
    static let xmark = Image(systemName: "xmark.square.fill")
    static let lightbulb = Image(systemName: "lightbulb.fill")
    
    static let change = Image(systemName: "arrow.left.arrow.right.square")
    
    static let device = Image(systemName: "iphone.radiowaves.left.and.right")
    static let clock = Image(systemName: "clock")
    
    static let one = Image(systemName: "1.circle.fill")
    static let two = Image(systemName: "2.circle.fill")
    static let three = Image(systemName: "3.circle.fill")
    
    static let closed = Image(systemName: "lock.fill")
    static let opened = Image(systemName: "lock.open.fill")
    
    static let swipe = Image(systemName: "arrow.left")
    static let swipeBidirectional = Image(systemName: "arrow.left")
    static let dragDown = Image(systemName: "arrow.down.circle")
    static let help = Image(systemName: "questionmark.circle")
    
    static let plus = Image(systemName: "plus")
    
    // MARK: - Info Assetsok
    static let dpv = Image("DurationPicker")
    static let moreOptionsView = Image("MoreOptions")
    
    static let star = Image(systemName: "pin")
    static let run = Image(systemName: "figure.run")
    
    static let canSleep = Image("allowedToSleep")
    static let noSleep = Image("noSleep1")
    
    static let chevron = Image(systemName: "chevron.compact.down")
}

