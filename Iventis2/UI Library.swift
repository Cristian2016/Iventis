//
//  UI Library.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 20.10.2024.
//

import SwiftUI

struct WillEnterForeground:ViewModifier {
    let publisher = NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)
    let action:() -> ()
    
    func body(content: Content) -> some View {
        content
            .onReceive(publisher) { _ in
                action()
            }
    }
    
    init(action: @escaping () -> Void) {
        self.action = action
    }
}

struct SwipeActionView<Content:View>:View {
    @State private var cellHeight = CGFloat(30.0)

    var body: some View {
        List {
            content.background { GeoReader }
        }
        .listStyle(.plain)
        .scrollIndicators(.hidden)
        .scrollDisabled(true)
        .frame(height: cellHeight)
    }
    
    private var GeoReader:some View {
        GeometryReader { proxy in
            Color.clear
                .onAppear {
                    cellHeight = proxy.size.height * 1.38
                }
        }
    }

    
    private let content:Content
    
    init(@ViewBuilder _ content: () -> Content) {
        self.content = content()
    }
}

struct SwipeActionable:ViewModifier {
    func body(content: Content) -> some View {
        SwipeActionView {
            content
        }
    }
}

extension View {
    ///allows any view to have action gestures right and left just like cells in a list
    func swipeActionable() -> some View {
        self
            .modifier(SwipeActionable())
    }
    
    func willEnterForeground(_ action: @escaping () -> ()) -> some View {
        self.modifier(WillEnterForeground(action: action))
    }
}

struct InnerShadow:ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    
    func body(content: Content) -> some View {
        let color = colorScheme != .dark ? Color.white : .black
        let innerColor = colorScheme != .dark ? Color.black : .white
        
        content
            .background(
                color
                    .shadow(.inner(
                        color: innerColor.opacity(0.28),
                        radius: 2, x: 1, y: 1)
                    ), in: .rect(cornerRadius: 6)
            )
    }
}

struct Circle_InnerShadow:ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    let show:Bool
    
    func body(content: Content) -> some View {
        let color = colorScheme != .dark ? Color.white : .black
        let innerColor = colorScheme != .dark ? Color.black : .white
        
        let value = show ? innerColor.opacity(0.28) : .clear
        content
            .background(color.shadow(.inner(color: value, radius: 2, x: 1, y: 1)), in: .circle)
    }
}

///it has one size for portrait and one for landsscape
struct MyDynamicFont:ViewModifier {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    var kind = Kind.regular
    
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }
    
    private var fontSize:CGFloat {
        switch kind {
            case .regular:
                isPortrait ? 30 : 50
            case .large:
                isPortrait ? 30 * 1.5 : 50 * 1.5
        }
    }
    
    func body(content: Content) -> some View {
        content
            .font(.system(size: fontSize))
    }
    
    enum Kind {
        case regular
        case large
    }
}

struct FixedSizeVStyle:LabelStyle {
    private let alignment:HorizontalAlignment
    
    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: alignment) {
            configuration.icon
                .font(.system(size: 30, weight: .medium))
            
            configuration.title
                .font(.system(size: 20))
        }
        .padding()
    }
    
    init(alignment: HorizontalAlignment = .center) {
        self.alignment = alignment
    }
}

struct ControlO_HStyle:LabelStyle {
    private let alignment:VerticalAlignment
    
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: alignment) {
            configuration.icon
                .fontWeight(.medium)
            
            configuration.title
                .font(.body)
        }
        .padding()
    }
    
    init(alignment: VerticalAlignment = .center) {
        self.alignment = alignment
    }
}

struct MyFont:ViewModifier {
    private let font:Font
    private var lineLimit:Int?
    
    func body(content: Content) -> some View {
        content
            .font(font)
            .minimumScaleFactor(0.1)
            .lineLimit(lineLimit)
    }
    
    init(font: Font, lineLimit: Int? = 1) {
        self.font = font
        self.lineLimit = lineLimit
    }
}

extension View {
    func myDynamicFont(kind: MyDynamicFont.Kind = .regular) -> some View {
        self.modifier(MyDynamicFont(kind: kind))
    }
    
    //title, 1 line
    func myFont(_ font:Font = .title, lineLimit:Int? = 1) -> some View {
        self.modifier(MyFont(font: font, lineLimit: lineLimit))
    }
    
    func interceptsGestures() -> some View {
        self.contentShape(.rect)
    }
    
    func divider(_ style:HierarchicalShapeStyle = .tertiary) -> some View {
        Divider()
            .overlay(style)
            .frame(height: 30)
    }
}

struct VStyle:LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.icon
            configuration.title
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(.primary)
        }
    }
}

struct VStyle3:LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.icon
                .font(.system(size: 34))

            configuration.title
                .font(.system(size: 20))
        }
        .fontWeight(.medium)
        .minimumScaleFactor(0.1)
        .padding([.top], 4)
    }
}

struct HStyle3:LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.icon
            configuration.title
                .multilineTextAlignment(.leading)
                .font(.system(size: 20, weight: .medium))
        }
        .font(.largeTitle)
        .fontWeight(.medium)
        .minimumScaleFactor(0.1)
    }
}

struct HStyle:LabelStyle {
    private let color:Color
    
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.icon
                .foregroundStyle(color)
            configuration.title
                .font(.system(size: 16))
                .foregroundStyle(.primary)
        }
    }
    
    init(_ color:Color = .primary) {
        self.color = color
    }
}

struct mStyle:LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.icon
            .overlay(alignment: .bottom) {
                configuration.title
                    .font(.system(size: 16))
                    .background(.thinMaterial)
            }
    }
}

struct ColorHLabel:LabelStyle {
    var color:Color? = nil
    
    func makeBody(configuration: Configuration) -> some View {
        let color = color?.opacity(0.12) ?? .clear
        
        HStack {
            configuration.icon
            configuration.title
                .fontWeight(.medium)
        }
        .padding(.init(top: 2, leading: 4, bottom: 2, trailing: 4))
        .background(color, in: .rect(cornerRadius: 4))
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

extension View {
    ///make sure it's used on a cell in a list
    func zeroCellInsets() -> some View {
        self.listRowInsets(EdgeInsets())
    }
}
