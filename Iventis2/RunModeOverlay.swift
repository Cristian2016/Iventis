//
//  CountersOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 14.11.2024.
//⚠️ 1 why this empty closure fixes Picker selecttion to update?

import SwiftUI
import MyPackage

struct RunModeOverlay: View {
    typealias Position = PaletteOverlay.Position
    
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(ViewModel.self) private var viewModel
    
    @AppStorage(.Key.tabs) private var selectedTab = TabName.presets.rawValue
    
    @Binding var scrollposition:Position?
    
    var selectedColor:Bubble.Color
            
    //MARK: -
    var body: some View {
        VStack {
            if isPortrait {
                CounterStack(selectedColor) {
                    createStopwatch(selectedColor)
                } _: {
                    withAnimation {
                        scrollposition = .durationPicker
                    }
                }
            }

            VStack {
                SegmentedPicker(selectedTab: $selectedTab)

                let isPresetsVisible = selectedTab == "presets"

                PresetsList(bubbleColor: selectedColor)
                    .opacity(isPresetsVisible ? 1.0 : 0.0)
                    .overlay {
                        RecentsList(bubbleColor: selectedColor)
                            .opacity(isPresetsVisible ? 0.0 : 1.0)
                    }
                    .frame(maxHeight: .infinity)
            }
            .padding(.top, 6)
            .task {
                await NotificationScheduler.shared.requestPermission()
            }
        }
    }
    
    //MARK: -
    private var layout:AnyLayout {
        verticalSizeClass == .regular ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
    }

    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }

    private var segmentedPicker:some View {
        Picker("More Timers", selection: $selectedTab) {
            Text(TabName.presets.displayName)
                .tag(TabName.presets.rawValue)
            Text(TabName.recents.displayName)
                .tag(TabName.recents.rawValue)
        }
        .pickerStyle(.segmented)
    }
    
    //MARK: -
    func createStopwatch(_ color:Bubble.Color) {
        Task {
            let _ = await viewModel.createBubble(.stopwatch, color: color)
            viewModel.secretary.palette(.dismiss)
        }
    }
    
    //MARK: -
    init?(_ selectedColor: Bubble.Color?, _ scrollPosition:Binding<Position?>) {
        guard let selectedColor else { return nil }
        
        _scrollposition = scrollPosition
        self.selectedColor = selectedColor
    }
    
    enum TabName:String {
        case presets
        case recents
        
        var displayName:String {
            self.rawValue.capitalized
        }
    }
}

extension RunModeOverlay {
    struct SegmentedPicker:View {
        @Binding var selectedTab:String
        @State private var shouldRedraw = false
        
        var body: some View {
            let _ = shouldRedraw
            
            Picker("More Timers", selection: $selectedTab) {
                Text(TabName.presets.displayName)
                    .tag(TabName.presets.rawValue)
                Text(TabName.recents.displayName)
                    .tag(TabName.recents.rawValue)
            }
            .pickerStyle(.segmented)
            .onChange(of: More.shared.show) { _, newValue in
                if !newValue {
                    shouldRedraw.toggle()
                }
            }
        }
    }
    
    struct CounterStack : View {
        let selectedColor: Bubble.Color
        
        let createStopwatch:() -> ()
        let createTimer:() -> ()
        
        var body: some View {
            let color = Color(selectedColor.name)
            
            HStack {
                Button {
                    createStopwatch()
                } label: {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color)
                        .overlay {
                            Text("Stopw")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                        }
                }
                
                Button {
                    createTimer()
                } label: {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color)
                        .overlay {
                            Text("Timer")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                        }
                }
            }
            .foregroundStyle(.white)
            .frame(height: 80)
        }
        
        init(_ selectedColor: Bubble.Color, _ createStopwatch: @escaping () -> Void, _ createTimer: @escaping () -> Void) {
            self.selectedColor = selectedColor
            self.createStopwatch = createStopwatch
            self.createTimer = createTimer
        }
    }
}

//#Preview {
//    CountersOverlay(selectedColor: .constant(.red))
//        .environment(ViewModel.shared)
//}
