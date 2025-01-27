//
//  TestView12.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 25.06.2025.
//

import SwiftUI

struct TestView12: View {
    @State private var selectedColor:Bubble.Color?
    @State private var textColor = Color.red
    
    var body: some View {
        NavigationView {
            VStack {
                Text("OK man")
                    .foregroundStyle(textColor)
                
                Circle()
                    .toolbar {
                        Menu {
                            //buttons
                            Button("Pula mea") {
                                
                            }
                            
                            Button {
                                textColor = .blue
                            } label: {
                                Label("Change Color", systemImage: "timer")
                            }
                        } label: {
                            Label("stopwatch", systemImage: "square")
                        } primaryAction: {
                            textColor = .orange
                        }
                        //not sure what it does
                        .menuIndicator(.hidden)
                        //tap button, menu stays visible
                        .menuActionDismissBehavior(.disabled)
                        .menuStyle(ButtonMenuStyle())
                    }
            }
        }
    }
    
    private var longPress:some Gesture {
        LongPressGesture()
            .onEnded { value in
                textColor = .blue
            }
    }
    
    private var Palette:some View {
        ColorPalette(selectedColor: $selectedColor)
            .safeAreaInset(edge: .top) {
                VStack {
                    Text("Colors")
                        .fontWeight(.bold)
                        .font(.largeTitle)
                    
                    Text(selectedColor?.displayName ?? "Choose one")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.regularMaterial)
            }
            .clipShape(.rect(cornerRadius: 30))
            .frame(height: 350)
            .padding()
    }
}

#Preview {
    TestView12()
        .environment(ViewModel.shared)
}
