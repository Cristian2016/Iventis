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

struct BubbleCell: View {
    @Environment(ViewModel.self) private var viewModel:ViewModel
    @Environment(\.scenePhase) private var phase
                
    private var bubble:Bubble
    
    var body: some View {
        let isRunning = bubble.updater.isRunning
        
        HStack {
            if isRunning { DynamicCapsule() }
            
            BubbleCellDisplay(bubble: bubble)
            .onTapGesture { handleTap() }
            .onLongPressGesture {
                viewModel.closeSession(of: bubble)
            }
            
            detailRectangle
        }
        .contentShape(.rect) //3
        .listRowBackground(bubble.favoriteDate == nil ? Color.clear : nil)
        .listRowInsets(.init(top: 18, leading: 10, bottom: 18, trailing: 10))
        .swipeActions(allowsFullSwipe: true) {
            controlButton
            moreOptionsButton
        }
        .swipeActions(edge: .leading, allowsFullSwipe: true) {
            favButton
            calButton
        }
        .task { @MainActor in
            await refreshAndKill()
        }
        .onChange(of: phase) {
            let returnsFromBackground = $0 == .background && $1 == .inactive
            
            if returnsFromBackground {
                Task {@MainActor in
                    await refreshAndKill()
                }
            }
        }
    }
    
    //MARK: - Lego
    private var calButton:some View {
        let calImage = bubble.hasCalendar ? "calendarSlash" : "calendar"
        let color = bubble.hasCalendar ? Color.gray : .blue
        
        return Button {
            bubble.toggleCalendar()
        } label: {
            Label("Calendar", image: calImage)
        }
        .tint(color)
    }
    
    private var favButton:some View {
        let image = bubble.favoriteDate != nil ? "star.slash" : "star"
        let color1 = bubble.favoriteDate != nil ? Color.gray : .purple
        
        return Button {
            bubble.toggleFavorite()
        } label: {
            Label("Favorite", systemImage: image)
        }
        .tint(color1)
    }
    
    private var controlButton:some View {
        Button {
            viewModel.secretary.control(.show, for: bubble)
        } label: {
            Label("Control", systemImage: "slider.horizontal.3")
        }
        .tint(.red)
    }
    
    private var moreOptionsButton:some View {
        Button {
            viewModel.secretary.moreOptions(.show, for: bubble)
        } label: {
            Label("More", systemImage: "ellipsis.circle.fill")
        }
        .tint(.gray)
    }
        
    private var detailRectangle:some View {
        Color.clear
            .overlay(alignment: .leading) {
                VStack(alignment: .leading) {
                    DynamicText(bubble.name)
                    if bubble.isTimer {
                        DynamicText(bubble.initialClock.hms)
                    }
                    DynamicSystemImage(.init(bubble.hasCalendar, "calendar"))
                }
            }
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .frame(minWidth: 100)
    }
    
    //MARK: -
    init?(bubble: Bubble?) {
        guard let bubble else { return nil } //2
        self.bubble = bubble
    }
    
    //MARK: -
    private func handleTap() {
        UserFeedback.singleHaptic(.medium)
        
        viewModel.toggle(bubble)
        bubble.updater.toggle() //2.1
    }
    
    ///Bubble.onAppear
    private func refreshAndKill() async {
        /*
         1 check if it's an overdue timer
         2 refresh bubble.timeComponents
         3 kill timer if overdue
         */
                
        let (isOverdue, date) = await ViewModel.shared.isOverdue(bubble) //1
        
        bubble.updater.refresh(isOverdue) //2
        
        if isOverdue {
            await ViewModel.shared.killTimer(bubble, at: date) //3
        }
    }
}

struct BubbleCircle:View {
    let bubble:Bubble
    
    var body: some View {
        let color = Color(bubble.color.name)
        let siriCounter = bubble.color == .siri
        
        if siriCounter {
            Circle()
                .fill(color)
                .strokeBorder(.secondary, lineWidth: 1)
                .frame(width: 30, height: 30)
        } else {
            Circle()
                .fill(color)
                .frame(width: 30, height: 30)
        }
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
            .padding([.top, .bottom])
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

//#Preview {
//    let bubble = Bubble(.timer(1800), .red)
//    bubble.hasCalendar = true
//    bubble.name = "Outdoor"
//
//    let context = bubble.modelContext
//
//    return BubbleCell(bubble: bubble)
//        .environment(ViewModel.shared)
//}

//#Preview {
//    DynamicCapsule()
//}
