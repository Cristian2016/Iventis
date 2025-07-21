//
//  Secretary.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//1 DurationPickerOverlay shows when a timer will be created, etc
//2
//3 ControlOverlay showing for Bubble
//6 Palette, BubbleNotes, LapNotes, Control, More and Move overlays (6)

import Foundation
import Observation
import SwiftUI
import SwiftData
import MyPackage

extension Image {
    static let bubbleDelete = Image(systemName: "trash")
}

@Observable @MainActor
final class Secretary: @unchecked Sendable {
    var leadingSwipeBubble:Bubble?

    //MARK: -
    var overlays = [Overlay]() //6 overlays
    
    var showAppStoreLabel = false
    
    var showBannerOverlay = false
    
    func bannerRankBubble(_ toggle:Toggle) {
        switch toggle {
            case .show:
                withAnimation {
                    showBannerOverlay = true
                }

                overlays.append(
                    .init(kind: .compactBubbleList,
                          dismissAction: { self.showBannerOverlay = false })
                )
            default:
                showBannerOverlay = false
                stripOverlay()
        }
    }
    
    var bubbleListFilter:Int?
    
    var sessionMoveOverlay:Session?
    
    func sessionMoveOverlay(_ toggle:Toggle, session:Session? = nil) {
        switch toggle {
            case .show:
                withAnimation {
                    sessionMoveOverlay = session
                    
                    overlays.append(
                        .init(
                            kind: .moveOverlay,
                            dismissAction: { self.sessionMoveOverlay = nil }
                        )
                    )
                }
                
            case .dismiss:
                guard sessionMoveOverlay != nil else { return }
                
                sessionMoveOverlay = nil
                stripOverlay()
        }
    }
    
    var paletteShows = false

    func palette(_ toggle:Toggle) {
        switch toggle {
            case .show:
                withAnimation {
                    paletteShows = true
                    
                    overlays.append(
                        .init(
                            kind: .palette,
                            dismissAction: { self.paletteShows = false }
                        )
                    )
                }
                
            case .dismiss:
                guard paletteShows else { return }
                
                paletteShows = false
                stripOverlay()
        }
    }
    
    func moreOverlay(_ toggle:Toggle) {
        switch toggle {
            case .show:
                withAnimation {
                    More.shared.show = true
                    
                    overlays.append(
                        .init(
                            kind: .moreOverlay,
                            dismissAction: { More.shared.show = false }
                        )
                    )
                }
                
            case .dismiss:
                guard More.shared.show else { return }
                
                More.shared.show = false
                stripOverlay()
        }
    }
    
    var scrollPosition:PaletteSheet.Position?
    var controlScrollPosition:RunModeView2.Position?
    
    var controlOverlayBubble:Bubble? //3
    
    func controlOverlay(_ toggle:Toggle, for bubble:Bubble? = nil) {
        switch toggle {
            case .show:
                controlOverlayBubble = bubble
                bubbleListFilter = bubble?.rank

                if path.isEmpty {
                    withAnimation {
                        bubbleListFilter = bubble?.rank
                    }
                }
                
                overlays.append(
                    .init(kind: .control,
                          dismissAction: {
                              self.controlOverlayBubble = nil
                              self.bubbleListFilter = nil
                          }
                         ))
            default:
                bubbleListFilter = nil
                stripOverlay()
        }
    }
    
    private(set) var moreOverlayBubble:Bubble?
    
    func moreOverlay(_ toggle:Toggle, for bubble:Bubble? = nil) {
        switch toggle {
            case .show:
                moreOverlayBubble = bubble
                if path.isEmpty {
                    bubbleListFilter = bubble?.rank
                }
                
                overlays.append(
                    .init(kind: .delayAndColor,
                          dismissAction: {
                              self.moreOverlayBubble = nil
                              self.bubbleListFilter = nil
                          }
                         ))
            default:
                moreOverlayBubble = nil
                bubbleListFilter = nil
                stripOverlay()
        }
    }
    
    //it can be bubble or lap notes
    var notesBubble:Bubble?
    
    var notesLap:Lap?
    
    func notesOverlay(_ toggle:Toggle, for notable:Notable? = nil) {
        switch toggle {
            case .show:
                if let lap = notable as? Lap {
                    notesLap = lap
                } else {
                    let bubble = notable as? Bubble
                    
//                    withAnimation {
                        notesBubble = bubble
//                    }
                    
                    if path.isEmpty {
                        bubbleListFilter = bubble?.rank
                    }
                }
                
                withAnimation {
                    overlays.append(
                        .init(
                            kind: .note,
                            dismissAction: { [self] in
                                notesLap = nil
                                notesBubble = nil
                                bubbleListFilter = nil
                            }
                        )
                    )
                }
                
            default:
                guard notesLap != nil || notesBubble != nil else { return }
                self.notesLap = nil
                self.notesBubble = nil
                self.bubbleListFilter = nil
                stripOverlay()
        }
    }
    
    func stripOverlay() {
        guard !overlays.isEmpty else { return }
        overlays.removeLast().dismissAction()
    }

    //MARK: -
    private(set) var circleConfirmationLabel:CircleConfirmationLabel.Content?
    
    private(set) var showLatestSessionMove = false
    
    func latestSessionMove(_ toggle:Toggle) {
        switch toggle {
            case .show:
                withAnimation {
                    showLatestSessionMove = true
                }
            default:
                withAnimation {
                    showLatestSessionMove = false
                }
        }
    }
        
    ///small round confirmations
    func confirmation(show content:CircleConfirmationLabel.Content?) {
        guard let content else {
            withAnimation {
                circleConfirmationLabel = nil
            }
            return
        }
        
        withAnimation(.default.delay(0.20)) {
            circleConfirmationLabel = content
        }
    }
        
    private(set) var addNoteButton:Lap?
    
    func addNoteButton(_ toggle:Toggle, lap:Lap?, animation:Animation? = .default) {
        switch toggle {
            case .show:
                withAnimation(animation) {
                    addNoteButton = lap
                }
                
            default:
                guard addNoteButton != nil else { return }
                withAnimation(animation) {
                    addNoteButton = nil
                }
        }
    }
    
    var showDetailViewTips = false
    
    static var bannerRank:Int?
    
    var showSleepAllowedConfirmation = false
    
    var sleepAllowed = false {
        didSet {
            showSleepAllowedConfirmation = true
        }
    }
    
    var path = [Bubble]() {
        didSet {
            if path.isEmpty {
                showDetailViewTips = false
                addNoteButton = nil
            }
        }
    }
    
    var detailViewHidden:Bool {
        path.isEmpty
    }
    
    var showSave:Bool {
        manager != nil && (manager?.isDurationValid ?? false)
    }
    
    //MARK: - DurationOverlay
    private(set) var manager:DurationPickerView.Manager?

    var showDP:Bool {
        get { manager != nil }
        set {
            manager = newValue ? nil : nil
        }
    }

    func setDPManager(to manager:DurationPickerView.Manager?) {
        guard let manager else {
            self.manager = nil
            return
        }
        
        //⚠️ why the delay just to enable animation???
        withAnimation {
            self.manager = manager
        }
    }
    
    //MARK: - 2
    func setup() async -> Bool {
        try? await Task.sleep(nanoseconds: 500_000_000)
        return UIApplication.shared.isIdleTimerDisabled
    }
                
    init() {
        observeMoveHistoryCreated()
        
        Task {
            sleepAllowed =  await !setup()
        }
        
        Task {@MainActor in
            Self.bannerRank =
            UserDefaults.shared.value(forKey: "bannerRank") as? Int
        }
    }
    
    var task:Task<(), Never>?
    
    private func observeMoveHistoryCreated() {
        let allNotifications = NotificationCenter.default.notifications(named: .moveHistoryWasCreated)
        
        task = Task {
            for await notification in allNotifications {
                if notification.name == .moveHistoryWasCreated {
                    latestSessionMove(.show)
                }
            }
        }
    }
}

extension Secretary {
    enum Toggle {
        case show
        case dismiss
    }
    
    enum OverlayKind {
        case palette
        case control
        case note
        case delayAndColor
        case moreOverlay
        case compactBubbleList
        case moveOverlay
    }
    
    struct Overlay {
        let kind:OverlayKind
        let dismissAction:() -> ()
    }
}
