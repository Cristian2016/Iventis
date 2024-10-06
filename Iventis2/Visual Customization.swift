//
//  Visual Customization.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 07.10.2024.
//

import SwiftUI

struct Visual_Customization: View {
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

struct ColorStyle:ButtonStyle {
    let color:Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(color)
    }
}
