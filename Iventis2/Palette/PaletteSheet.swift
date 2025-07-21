//
//  PaletteView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.10.2024.
//https://medium.com/@jakir/various-kind-of-grid-views-in-swiftui-a-comprehensive-guide-5650511937a0
//⚠️ 1 use this or else picker will not update, if another overlay is shown and then dismissed
//2 Stack(Views).scrollTargetLayout
//https://serialcoder.dev/text-tutorials/swiftui/scrolling-programmatically-with-scrollposition-in-swiftui/#:~:text=It's%20sometimes%20necessary%20to%20make,just%20a%20few%20easy%20steps.

import SwiftUI
import MyPackage
import SwiftData

struct PaletteSheet: View {
    @AppStorage(.Key.optionPurchase) private var optionPurchase:Date?

    @State private var chosenColor:Bubble.Color?

    @Environment(AppStoreLink.Store.self) private var appStore
    @Environment(ViewModel.self) private var viewModel

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    @AppStorage(.Key.showInfo) private var showInfo = true

    //MARK: -
    var body: some View {
        let showAppStoreLabel = !appStore.fullAccess && viewModel.secretary.showAppStoreLabel
        VStack {
            if let chosenColor {
                CapsuleTitle(.palette(chosenColor))
            } else {
                Text("Counter")
                    .font(.largeTitle)
                    .fontWeight(.bold)
            }

            Text("Choose color and run mode.")
                .foregroundStyle(.secondary)

            ScrollViewReader { proxy in
                List {
                    Section {
                        ColorPalette(selectedColor: $chosenColor)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets())
                            .id(Position.palette)
                    } header: {
                        Text(chosenColor == nil ? "Colors" : chosenColor!.displayName)
                    }

                    Section {
                        if let chosenColor {
                            RunModeView2(chosenColor)
                                .id(Position.runMode)
                        } else {
                            Text(info)
                        }
                    } header: {
                        SessionHeader(title: "Run Mode", info: info)
                    }
                }
                .onChange(of: chosenColor) {
                    if $1 != nil {
                        withAnimation {
                            proxy.scrollTo(Position.runMode, anchor: .bottom)
                        }
                    }
                }
                .overlay {
                    if showAppStoreLabel {
                        AppStoreLink()
                    }
                }
            }
        }
        .onDisappear {
            viewModel.secretary.scrollPosition = nil
        }
        .task {
            await appStore.setFullAccessKey()
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.fraction(0.62), .fraction(1.0)]) //0.61
        .presentationBackground(.ultraThinMaterial)
        .padding(.top)
    }

    private let info:LocalizedStringKey = "Run the counter as a stopwatch or timer. In 'Recents' long tap duration to remove. Easily change run mode: Swipe left on counter > Choose 'Control' > 'Run Mode'"

    //MARK: -
    private var Palette:some View {
        let showAppStoreLabel = !appStore.fullAccess && viewModel.secretary.showAppStoreLabel

        return ColorPalette(selectedColor: $chosenColor)
            .containerRelativeFrame(.horizontal)
            .id(Position.palette)
            .blur(radius: showAppStoreLabel ? 8.0 : 0.0)
            .brightness(showAppStoreLabel ? -0.2 : 0.0)
    }

    private var layout:AnyLayout {
        isPortrait ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
    }

    //MARK: -
    func createStopwatch(_ color:Bubble.Color) {
        Task {
            let _ = await viewModel.createBubble(.stopwatch, color: color)
            viewModel.secretary.palette(.dismiss)
        }
    }

    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }

    private var height:CGFloat {
        verticalSizeClass == .regular ? 360 : 320
    }

    //MARK: -
    private func createStopwatch(with bubbleColor:Bubble.Color) {
        Task {
            let _ = await viewModel.createBubble(.stopwatch, color: bubbleColor)
        }

        delayExecution(.now() + 0.2) {
            viewModel.secretary.palette(.dismiss)
        }
    }
}

extension PaletteSheet {
    enum Position {
        case palette
        case runMode
    }
}

#Preview {
    let vm:ViewModel = {
        let vm = ViewModel.shared
        vm.secretary.palette(.show)
        return vm
    }()

    PaletteSheet()
        .environment(vm)
}

