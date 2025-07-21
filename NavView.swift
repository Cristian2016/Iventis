//
//  NavView.swift
//  FlexCount
//
//  Created by Cristian Lapusan on 13.10.2025.
//

import SwiftUI

extension BottomHintOverlay {
    struct Info:Identifiable, Hashable {
        var id = UUID()

        let title:String
        let detail:LocalizedStringKey
        var image:String?
    }
}
