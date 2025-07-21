//
//  ControlSheet.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 20.09.2025.
//1 both modifiers work together

import SwiftUI

struct ControlSheet: View {
    private let initialColor:Bubble.Color
    @State private var chosenColor:Bubble.Color?

    @Environment(ViewModel.self) private var viewModel

    @AppStorage(.Key.showInfo) private var showInfo = true

    private var bubble:Bubble

    var body: some View {
        VStack {
            CapsuleTitle(.bubble(bubble))

            List {
                RunModeView(bubble: bubble)
                DeleteResetButtons(bubble: bubble)
                StartDelayView(bubble: bubble)

                Section {
                    ColorPalette(selectedColor: $chosenColor)
                        .onChange(of: chosenColor) { _, newColor in
                            userChose(newColor)
                        }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                } header: {
                    let colorName = chosenColor?.displayName ?? "No Color"
                    let value = LocalizedStringKey(colorName)
                    SessionHeader(title: value, info: "Choose a different color for the counter.")
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.fraction(0.62), .fraction(1.0)]) //0.61
        .presentationBackground(.ultraThinMaterial)
        .padding(.top)
        .ignoresSafeArea()
    }

    func userChose(_ newColor:Bubble.Color?) {
        guard newColor != initialColor else { return }

        viewModel.change(color: newColor, for: bubble)
        dismiss()
    }

    func dismiss() { viewModel.secretary.moreOverlay(.dismiss) }

    init?(_ bubble: Bubble?) {
        guard let bubble else { return nil }

        _chosenColor = State(initialValue: bubble.color)
        self.bubble = bubble

        self.initialColor = bubble.color
    }
}

#Preview {
    ControlSheet(.init(.stopwatch, .red))
        .environment(ViewModel.shared)
}


struct SessionHeader:View {
    @State private var isTapped = false
    let title:LocalizedStringKey
    let info:LocalizedStringKey

    @AppStorage(.Key.showInfo) private var showInfo = true

    var body: some View {
        HStack {
            Text(title)

            if showInfo {
                Image.info
                    .foregroundStyle(.blue)
            }
        }
        .onTapGesture {
            isTapped.toggle()
        }
        .popover(isPresented: $isTapped) {
            ScrollView {
                Text(info)
            }
            .frame(minHeight: 120)
            .padding()
            .presentationCompactAdaptation(.popover)
        }
    }
}
