//
//  FavoritesLabel.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 23.10.2024.
//

import SwiftUI

struct FavoritesLabel: View {
    @Binding var hide:Bool
    
    var body: some View {
        let title:LocalizedStringKey = hide ? "Show All" : "\(Image.star) Favorites Only"
        
        VStack {
            Text(title)
            Image.chevron
        }
        .font(.overlaySubTitle)
    }
}

#Preview {
    FavoritesLabel(hide: .constant(true))
}
