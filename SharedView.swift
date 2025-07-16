//
//  SharedView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 20.07.2025.
//

import SwiftUI

struct SharedView: View {
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
            .onAppear {
                UserDefaults.shared.set("called", forKey: "onWidgetAppear")
            }
    }
}

#Preview {
    SharedView()
}
