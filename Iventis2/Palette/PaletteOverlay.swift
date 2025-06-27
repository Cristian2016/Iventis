//
//  PaletteView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//https://medium.com/@jakir/various-kind-of-grid-views-in-swiftui-a-comprehensive-guide-5650511937a0
//⚠️ 1 use this or else picker will not update, if another overlay is shown and then dismissed
//2 Stack(Views).scrollTargetLayout

import SwiftUI
import MyPackage
import SwiftData

struct PaletteOverlay: View {
    @AppStorage(.Key.optionPurchase) private var optionPurchase:Date?
    
    @State private var selectedColor:Bubble.Color?
    @State private var scrollPosition:Position? = .palette
    
    @Environment(AppStoreLink.Store.self) private var appStore
    @Environment(ViewModel.self) private var viewModel
    
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var Palette:some View {
        let showAppStoreLabel = !appStore.fullAccess && viewModel.secretary.showAppStoreLabel

        return ColorPalette(selectedColor: $selectedColor)
            .containerRelativeFrame(.horizontal)
            .id(Position.palette)
            .blur(radius: showAppStoreLabel ? 8.0 : 0.0)
            .brightness(showAppStoreLabel ? -0.2 : 0.0)
    }

    private var layout:AnyLayout {
        isPortrait ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
    }

    func createStopwatch(_ color:Bubble.Color) {
        Task {
            let _ = await viewModel.createBubble(.stopwatch, color: color)
            viewModel.secretary.palette(.dismiss)
        }
    }

    //MARK: -
    var body: some View {
        let showAppStoreLabel = !appStore.fullAccess && viewModel.secretary.showAppStoreLabel

        let transition = viewModel.secretary.transition
        
        AdaptableOverlay1(transition: transition) {
            layout {
                Handle()

                VStack {
                    MixedHeader(scrollPosition, selectedColor)
                    if let selectedColor, !isPortrait {
                        RunModeOverlay.CounterStack(selectedColor) {
                            createStopwatch(selectedColor)
                        } _: {
                            withAnimation {
                                scrollPosition = .durationPicker
                            }
                        }
                    }
                }

                ScrollView(.horizontal) {
                    LazyHStack {
                        Palette

                        RunModeOverlay(selectedColor, $scrollPosition)
                            .containerRelativeFrame(.horizontal)
                            .id(Position.runModes)

                        DurationPickerOverlay(viewModel.secretary.manager)
                            .containerRelativeFrame(.horizontal)
                            .id(Position.durationPicker)
                    }
                    .scrollTargetLayout() //2
                }
                .clipShape(.rect(cornerRadius: showAppStoreLabel ? 10 : 0))
                .scrollTargetBehavior(.viewAligned) //2
                .scrollIndicators(.hidden)
                .scrollPosition(id: $scrollPosition)
                .onDisappear { selectedColor = nil }
                .onChange(of: selectedColor) { _, _ in
                    withAnimation {
                        scrollPosition = .runModes
                    }
                }
                .onChange(of: scrollPosition) {
                    handleScrollPositionChange($0, $1)
                    viewModel.secretary.scrollPosition = $1
                }
                .overlay {
                    if showAppStoreLabel {
                        AppStoreLink()
                    }
                }
            }
            .frame(height: height)
            .onDisappear {
                viewModel.secretary.scrollPosition = nil
                viewModel.secretary.setDPManager(to: nil)
            }
            .task {
                await appStore.setFullAccessKey()
            }
        } bottom: {
            if !appStore.fullAccess {
                LimitedVersionAlert()
            }
        } dragAction: {
            viewModel.secretary.palette(.dismiss)
        }
    }
    
    //MARK: -
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }
    
    private var height:CGFloat {
        verticalSizeClass == .regular ? 360 : 320
    }
    
    //MARK: -
    private var infoText:LocalizedStringKey? {
        switch scrollPosition {
            case .runModes:
                "Tap header."
            case .durationPicker:
                viewModel.secretary.showSave ?
                "Drag panel down to save." : "Long tap duration to delete."
            default:
                nil
        }
    }
    
    private func handleScrollPositionChange(_ old:Position?, _ new:Position?) {
        if old == .palette && new == .runModes {
            if let selectedColor {
                let manager = DurationPickerOverlay.Manager(.createTimer(selectedColor))
                viewModel.secretary.setDPManager(to: manager)
            }
        }
        
        if old == .durationPicker {
            viewModel.secretary.manager?.resetWheel()
        }
    }
    
    private func createStopwatch(with bubbleColor:Bubble.Color) {
        Task {
           let _ = await viewModel.createBubble(.stopwatch, color: bubbleColor)
        }
        
        delayExecution(.now() + 0.2) {
            viewModel.secretary.palette(.dismiss)
        }
    }
    
    init?(_ show:Bool) {
        guard show else { return nil }
    }
}

extension PaletteOverlay {
    struct MixedHeader:View {
        let scrollPosition:PaletteOverlay.Position?
        let selectedColor:Bubble.Color?
        
        var body: some View {
            Color.clear
                .frame(height: 60)
                .overlay {
                    if scrollPosition == .durationPicker {
                        CapsuleTitle(.palette(selectedColor))
                    } else {
                        Header
                    }
                }
        }
        
        private var name:String {
            switch scrollPosition {
                case .palette:
                    return selectedColor?.displayName ?? "Choose color."
                case .runModes: return "Choose run mode."
                case .durationPicker: return "Choose duration."
                case .none: return ""
            }
        }
        
        private var Header:some View {
            VStack {
                Text("Counter")
                    .font(.system(size: 100, weight: .bold))
                    .minimumScaleFactor(0.1)
                
                Text(name)
                    .font(.system(size: 24))
                    .minimumScaleFactor(0.1)
                    .foregroundStyle(.secondary)
            }
            .frame(height: 70)
            .frame(maxWidth: .infinity)
            .padding(.bottom, 8)
            .interceptsGestures()
        }
        
        init(_ scrollPosition: PaletteOverlay.Position?, _ selectedColor: Bubble.Color?) {
            self.scrollPosition = scrollPosition
            self.selectedColor = selectedColor
        }
    }
    
    enum Position {
        case palette
        case runModes
        case durationPicker
    }
}
 
#Preview {
    let vm:ViewModel = {
        let vm = ViewModel.shared
        vm.secretary.palette(.show)
        return vm
    }()
    
    PaletteOverlay(true)
        .environment(vm)
}
 
