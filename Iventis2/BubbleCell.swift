//
//  BubbleCell.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 23.10.2024.
//1 it must post Notification on mQueue. BubbleCell cannot receive notifications from backgroundQueues
//2 will it protect against crash when bubble deleted?
//3 without it tap on background does not work

import SwiftUI
import Foundation
import MyPackage
import SwiftData

extension NSNotification.Name {
    static let bubbleNoteChanged = NSNotification.Name("bubbleNoteChanged")
}

struct BubbleCell: View {
    @Environment(ViewModel.self) private var viewModel:ViewModel
    
    @AppStorage("showActiveSessionLabel") private var showActiveSessionLabel = true
    @AppStorage("bannerRank", store: .shared) private var bannerRank = -1
        
    private var bubble:Bubble
    
    //MARK: -
    var body: some View {
        if !bubble.markedForDeletion {
            let isRunning = bubble.updater.isRunning
            
            HStack {
                if isRunning { DynamicCapsule() }
                
                Display(bubble: bubble)
                    .onTapGesture { toggleBubble() }
                    .onLongPressGesture { viewModel.closeSession(of: bubble) }
                
                RightSide
            }
            .disableAnimation()
            .interceptsGestures() //3
            .listRowBackground(bubble.favoriteDate == nil ? Color.clear : nil)
            .onTapGesture { toggleDetailView() }
            .onLongPressGesture { showNotes() }
            .swipeActions(allowsFullSwipe: true) {
                ControlButton
                LockScreenButton
            }
            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                FavoriteButton
            }
            .overlay(alignment: .topTrailing) {
                LockScreenBannerLabel(bubble: bubble, bannerRank: bannerRank)
            }
            .overlay {
                StartDelayButton(startDelay: bubble.startDelay)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
    
    //MARK: - Lego
    private var FavoriteButton:some View {
        let image = bubble.favoriteDate != nil ? "star.slash" : "star"
        let color1 = bubble.favoriteDate != nil ? Color.gray : .purple2.opacity(0.6)
        let name = bubble.favoriteDate != nil ? "Unfav" : "Favorite"

        return Button {
            viewModel.toggleFavorite(for: bubble)
        } label: {
            Label(name, systemImage: image)
        }
        .tint(color1)
    }

    private var bubbleHasBanner:Bool {
        Secretary.bannerRank == bubble.rank
    }

    private var LockScreenButton:some View {
        let bubbleHasBanner = self.bubbleHasBanner

        return Button {
            UserFeedback.singleHaptic(.medium)

            guard bubbleHasBanner else {
                viewModel.setBannerRank(.value(bubble.rank))
                viewModel.secretary.confirmation(show: .lockScreen)
                viewModel.secretary.leadingSwipeBubble = nil

                return
            }

            viewModel.secretary.bannerRankBubble(.show)

            viewModel.secretary.leadingSwipeBubble = nil
        } label: {
            Label("Lock Screen", image: "lockScreen")
        }
        .tint(.gray)
    }

    private var ControlButton:some View {
        Button {
            viewModel.secretary.controlOverlay(.show, for: bubble)
        } label: {
            Label("Control", systemImage: "slider.vertical.3")
        }
        .tint(.red)
    }

    private var RightSide:some View {
        HStack {
            VStack(alignment: .leading) {
                DynamicText(bubble.note)
                    .onLongPressGesture {
                        if bubble.note == .Hint.counterNote {
                            viewModel.secretary.notesOverlay(.show, for: bubble)
                            viewModel.removeNote(for: bubble)
                        } else {
                            viewModel.removeNote(for: bubble)
                            if let latestSession = bubble.latestSession {
                                viewModel.updateEvent(
                                    .title, for: latestSession.persistentModelID
                                )
                            }
                        }
                    }
                
                if bubble.isTimer {
                    DynamicText(bubble.initialClock.hms)
                }
                
                //⚠️ causes crash when bubble.reset called
                let show = !(bubble.latestSession?.isClosed ?? true)
                if show && showActiveSessionLabel {
                    SmallDynamicImage(.init(show, "active"))
                }
            }
            Spacer()
        }
        .frame(minWidth: 110)
    }
    
    //MARK: -
    init?(bubble: Bubble?) {
        guard let bubble else { return nil } //2
        self.bubble = bubble
    }
    
    //MARK: -
    private func showNotes() {
        viewModel.secretary.notesOverlay(.show, for: bubble)
    }
    
    private func toggleBubble() {
        UserFeedback.singleHaptic(.medium)
        viewModel.toggle(bubble) //model
        bubble.updater.toggle() //UI bubbleCell.display
    }
    
    private func toggleDetailView() {
        let showDetailView = viewModel.secretary.path.isEmpty
        viewModel.secretary.path = showDetailView ? [bubble] : []
    }
}

struct BubbleCircle:View {
    @Environment(ViewModel.self) private var viewModel:ViewModel
    @Environment(\.scenePhase) private var phase
    
    var bubble:Bubble
    private let color:Color
    
    private var siriCounter:Bool { bubble.color == .siri }
    
    var body: some View {
        if !bubble.markedForDeletion {
            Circle()
                .fill(color)
                .strokeBorder(strokeColor, lineWidth: 1)
                .frame(width: 30, height: 30)
        }
    }
    
    private var strokeColor:Color {
        siriCounter ? Color.secondary : .clear
    }
    
    init(bubble: Bubble) {
        self.bubble = bubble
        self.color = Color(bubble.color.name)
    }
}

struct DynamicText:View {
    @Environment(\.verticalSizeClass) private var sizeClass
    private let content:String
    
    var body: some View {
        let font = sizeClass == .regular ? Font.min : .max
        
        Text(content)
            .font(font)
    }
    
    init?(_ content:String?) {
        guard let content else { return nil }
        self.content = content
    }
}

struct DynamicCapsule:View {
    var body: some View {
        Capsule()
            .foregroundStyle(.darkGreen)
            .frame(width: 6)
            .padding([.top, .bottom], 6)
    }
}

struct DynamicSystemImage:View {
    @Environment(\.verticalSizeClass) private var sizeClass
    private let imageName:String
    private let show:Bool
    
    var body: some View {
        let font = sizeClass == .regular ? Font.min : .max
        
        if show {
            Image(systemName: imageName)
                .font(font)
        }
    }
    
    init?(_ content:Content) {
        self.imageName = content.image
        self.show = content.show
    }
    
    struct Content {
        let show:Bool
        let image:String
        
        init(_ show: Bool, _ image: String) {
            self.show = show
            self.image = image
        }
    }
}

struct SmallDynamicImage:View {
    @Environment(\.verticalSizeClass) private var sizeClass
    private let imageName:String
    private let show:Bool
    
    var body: some View {
        let fontSize = sizeClass == .regular ? CGFloat(16) : 25
        
        if show {
            Image(imageName)
                .font(.system(size: fontSize, weight: .medium))
        }
    }
    
    init?(_ content:Content) {
        self.imageName = content.image
        self.show = content.show
    }
    
    struct Content {
        let show:Bool
        let image:String
        
        init(_ show: Bool, _ image: String) {
            self.show = show
            self.image = image
        }
    }
}

struct DynamicImage:View {
    @Environment(\.verticalSizeClass) private var sizeClass
    private let imageName:String
    
    var body: some View {
        let font = sizeClass == .regular ? Font.min : .max
        
        Image(imageName)
            .font(font)
    }
    
    init?(_ content:Content) {
        guard content.show else { return nil }
        
        self.imageName = content.image
    }
    
    struct Content {
        let show:Bool
        let image:String
        
        init(_ show: Bool, _ image: String) {
            self.show = show
            self.image = image
        }
    }
}
