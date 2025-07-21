//
//  TwoButtons.swift
//  Test10
//
//  Created by Cristian Lapusan on 05.08.2025.
//

import SwiftUI

struct TwoButtons<B:View, B1:View, B2:View>: View {
    @State private var expand = false

    private let b:B
    private let b1:B1
    private let b2:B2

    private let action1:() -> ()
    private let action2:() -> ()

    var body: some View {
        ZStack {
            Button {
                withAnimation {
                    expand.toggle()
                }
            } label: {
                b
            }

            if expand {
                HStack {
                    Button {
                        action1()
                        expand = false
                    } label: {
                        b1
                    }
                    .buttonStyle(.bordered)

                    Button {
                        action2()
                        expand = false
                    } label: {
                        b2
                    }
                    .buttonStyle(.bordered)
                }
                .background(in: .rect(cornerRadius: 10))
                .transition(.scale(0.4))
            }
        }
    }

    init(@ViewBuilder _ b:() -> B,
    @ViewBuilder _ b1:() -> B1,
    @ViewBuilder _ b2:() -> B2,
    action1:@escaping () -> (),
    action2:@escaping () -> ()) {

        self.b = b()
        self.b1 = b1()
        self.b2 = b2()

        self.action1 = action1
        self.action2 = action2
    }
}

#Preview {
    TwoButtons({ Text("Puii Mea") }, { Text("Action 1") }, { Text("Action 2") }, action1: {  }, action2: {  })
}
