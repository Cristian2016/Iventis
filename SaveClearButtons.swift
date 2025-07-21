//
//  SaveClearButtons.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 07.10.2025.
//

import SwiftUI

struct SaveClearButtons: View {
    @Binding var show:Bool

    let saveAction:() -> ()
    let clearAction:() -> ()

    var body: some View {
        if show {
            HStack {
                SaveButton
                ClearButton
            }
            .buttonStyle(.glassProminent)
            .labelStyle(.iconOnly)
            .font(.title)
        }
    }

    private var SaveButton:some View {
        Button {
            saveAction()
        } label: {
            Label("Save", systemImage: "checkmark")
                .frame(maxWidth: .infinity)
        }
        .tint(.green)
    }

    private var ClearButton:some View {
        Button {
            clearAction()
        } label: {
            Label("Clear", systemImage: "xmark")
                .frame(maxWidth: .infinity)
        }
        .tint(.red)
    }
}

//#Preview {
//    SaveClearButtons()
//}
