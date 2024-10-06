//
//  UI Library.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 20.10.2024.
//

import SwiftUI

struct VStyle:LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.icon
            configuration.title
                .font(.system(size: 20, weight: .medium))
        }
    }
}

struct TwoSymbols:LabelStyle {
    var smallSubtitle:String?
    let symbol2:String
    
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.icon
            if let smallSubtitle {
                Text(smallSubtitle)
                    .font(.system(size: 20))
            }
            Image(systemName: symbol2)
                .font(.system(size: 24))
        }
    }
}

struct SmallTitleSymbol:LabelStyle {
    var smallSubtitle:String?
    
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.title
            configuration.icon
        }
        .font(.system(size: 20))
    }
}

struct TitleSymbol:LabelStyle {
    var smallSubtitle:String?
    
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.title
            if let smallSubtitle {
                Text(smallSubtitle)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            configuration.icon
        }
    }
}

struct TitleSymbol1:LabelStyle {
    var smallSubtitle:String?
    
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.title
            if let smallSubtitle {
                Text(smallSubtitle)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            configuration.icon
        }
    }
}

struct GridDigit:ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let opacity = configuration.isPressed ? 0.3 : 1.0
        
        Color.buttonBackground
            .overlay {
                configuration.label
            }
            .opacity(opacity)
    }
}

