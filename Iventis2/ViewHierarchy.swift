//
//  ContentView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//

import SwiftUI
import SwiftData
import MyPackage

struct ViewHierarchy: View {
    @Environment(ViewModel.self) private var viewModel

    var body: some View {
        @Bindable var more = More.shared
        @Bindable var secretary = viewModel.secretary //⚠️

        NavigationStack(path: $secretary.path) {
            BubbleList(secretary.bubbleListFilter)
                .navigationTitle(Text("")) //hides text on backButton
                .navigationBarTitleDisplayMode(.inline)
                .overlay(alignment: .bottom) {
                    VStack {
                        BannerKillDot()
                        BannerWarning()
                    }
                }
                .sheet(isPresented: $more.show) {
                    MoreSheet(More.shared.show)
                }
                .sheet(isPresented: $secretary.paletteShows) {
                    PaletteSheet()
                }
                .sheet(item: $secretary.controlOverlayBubble) { item in
                    ControlSheet(secretary.controlOverlayBubble)
                }
                .sheet(item: $secretary.notesLap) { item in
                    LapNotesSheet(secretary.notesLap)
                }
                .sheet(item: $secretary.notesBubble) { item in
                    BubbleNotesSheet(secretary.notesBubble)
                }
        }
    }
}

extension Date {
    var isToday:Bool {
        isSameDay(as: .now)
    }
}
