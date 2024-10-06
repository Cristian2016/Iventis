//
//  CountersOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 14.11.2024.
//⚠️ 1 why this empty closure fixes Picker selecttion to update?

import SwiftUI
import MyPackage

struct CountersOverlay: View {
    typealias Manager = DurationPickerOverlay.Manager
        
    @Binding var selectedColor:Bubble.Color?
    @AppStorage(.Key.tabs) private var selectedTab = TabName.presets.rawValue
    @Environment(ViewModel.self) private var viewModel
    
    @Environment(\.modelContext) private var modelContext
    
    private var headerView:some View {
        VStack {
            Text("Counters")
                .font(.system(size: 30, weight: .bold))
            Text("'\(selectedColor?.displayName ?? "No Color")' color.")
                .font(.system(size: 22))
                .foregroundStyle(.secondary)
        }
    }
    
    func createStopwatch(_ color:Bubble.Color) {
        Task {
            let _ = await viewModel.create(.stopwatch, color: color)
        }
        viewModel.secretary.pallete(.hide)
    }
    
    var body: some View {
        if let selectedColor {
            AdaptableOverlay {
                VStack {
                    headerView
                    
                    CounterButtons(selectedColor) {
                        createStopwatch(selectedColor)
                    } action2: {
                        let manager = Manager(.createTimer(selectedColor))
                        viewModel.secretary.toggleDurationOverlay(manager)
                    }
                }
            }
            bottom: {
                VStack {
                    segmentedPicker
                    
                    TabView(selection: $selectedTab) {
                        PresetsList(bubbleColor: selectedColor)
                            .tag(TabName.presets.rawValue)
                        
                        RecentsList(bubbleColor: selectedColor)
                            .tag(TabName.recents.rawValue)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                }
            }
            dragAction: {
                self.selectedColor = nil
            }
            .task {
                await LocalNotifications.shared.requestPermission()
            }
        }
    }
    
    private var segmentedPicker:some View {
        Picker("More Timers", selection: $selectedTab) {
            Text(TabName.presets.rawValue.capitalized).tag(TabName.presets.rawValue)
            Text(TabName.recents.rawValue.capitalized).tag(TabName.recents.rawValue)
        }
        .pickerStyle(.segmented)
    }
    
    private func dismissPalette() {
        viewModel.secretary.toggleDurationOverlay(nil)
        viewModel.secretary.pallete(.hide)
    }
    
    enum TabName:String {
        case presets
        case recents
    }
}

#Preview {
    CountersOverlay(selectedColor: .constant(.red))
        .environment(ViewModel.shared)
}
