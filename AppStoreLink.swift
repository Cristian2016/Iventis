//
//  AppStoreLink.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 06.07.2025.
//
//https://swiftwithmajid.com/2023/08/01/mastering-storekit2/

import SwiftUI
import StoreKit
import Observation

struct AppStoreLink: View {
    @Environment(Store.self) private var appStore

    @Environment(ViewModel.self) private var viewModel
    @AppStorage(.Key.appPurchase) private var appPurchase:Date?
    @AppStorage(.Key.optionPurchase) private var optionPurchase:Date?

    var body: some View {
        let secretary = viewModel.secretary

        Color.clear
            .interceptsGestures()
            .overlay {
                VStack {
                    ProductView(id: .productID)
                    //.productIconBorder() //shows a square icon
                        .productDescription(.visible)
                        .productViewStyle(.compact)
                        .fontWeight(.medium)
                        .font(.largeTitle)
                        .storeButton(.visible, for: .restorePurchases)
                        .onInAppPurchaseStart { option in //product
                            do {
                                let result = try await option.purchase()

                                switch result {
                                    case .success(let result):
                                        if let transaction = try? result.payloadValue {
                                            secretary.showAppStoreLabel = false
                                            optionPurchase = transaction.purchaseDate
                                            UserDefaults.shared.set(true, forKey: "userHasFullAccess")

                                            await transaction.finish()
                                        }

                                    case .pending:
                                        print("it's pending stupid")
                                    case .userCancelled:
                                        print("userCancelled: buy view was dismissed")
                                    default:
                                        print("no idea what that is")
                                }
                            } catch let error {
                                print("purchase error \(error)")
                            }
                        }

                    RestorePurchaseButton
                }
                .padding()
                .background(.regularMaterial, in: .rect(cornerRadius: 20))
                .padding()
            }
            .clipShape(.rect(cornerRadius: 10))
            .padding(.bottom, 4)
            .padding(.horizontal)
            .task {
                await appStore.setProducts()
            }
    }

    private var RestorePurchaseButton:some View {
        Button {
            Task {
                do {
                    try await AppStore.sync()
                } catch {
                    print(error)
                }
            }
        } label: {
            Text("Restore Purchase")
                .foregroundStyle(.blue)
        }
        .buttonStyle(.bordered)
        .tint(.white)
    }
}

struct LimitedVersionAlert:View {
    @State private var showPopover = false

    var body: some View {
        Text("The free version is limited to two counters. You can also [reuse counters](ez://reuseCounters).")
            .padding()
            .lineLimit(2)
            .minimumScaleFactor(0.5)
            .onOpenURL { url in
                if url.absoluteString.contains("reuseCounters") {
                    withAnimation {
                        showPopover.toggle()
                    }
                }
            }
            .popover(isPresented: $showPopover) {
                PopoverView(content: .init(body: "You can reuse existing counters in two ways:\n- reset counter: swipe left on counter > 'Control' > '\(Image.reset) Reset'\n- change counter run mode: swipe left on counter > select 'Control'"))
            }
    }
}

extension AppStoreLink {
    @MainActor @Observable
    final class Store {
        private(set) var products = [Product]()

        func setProducts() async {
            do {
                products = try await Product.products(for: [.productID])
                print("products was set \(products.count)")
            } catch let error {
                print("fetching products error \(error)")
            }
        }

        //app purchase date. app.product: unlimited0 option
        var app_PurchaseDate:Date? {
            //customer’s purchase of the app, cryptographically signed by the App Store.
            get async {
                let transaction = try? await AppTransaction.shared.payloadValue
                return transaction?.originalPurchaseDate
            }
        }

        //app.product purchase date. app and app.product are different things
        var option_PurchaseDate:Date? {
            get async {
                let products = try? await Product.products(for: [.productID])
                let latestVerificationResult = await products?.first?.latestTransaction

                switch latestVerificationResult {
                    case .verified(let transaction):
                        let date = transaction.originalPurchaseDate
                        print("originalPurchaseDate \(date)")
                        return date
                    default:
                        return nil
                }
            }
        }

        func userHasFullAccess() async -> Bool {
            guard let appPurchaseDate = await app_PurchaseDate else {
                return await option_PurchaseDate == nil ? false : true
            }

            print("app purchase date \(appPurchaseDate)")

            guard appPurchaseDate > referenceDate else {
                return appPurchaseDate > limitReferenceDate ? true : false
            }

            return await option_PurchaseDate == nil ? false : true
        }

        func setFullAccessKey() async {
            guard !fullAccess else { return }

            let value = await userHasFullAccess()

            print("user has full access \(value)")

            UserDefaults.shared.set(value, forKey: "userHasFullAccess")
        }

        var fullAccess:Bool {
            if let value = UserDefaults.shared.value(forKey: "userHasFullAccess") as? Bool {
                return value
            }

            return false
        }

        private let referenceDate:Date = {
            let components = DateComponents(year: 2025, month: 7, day: 9)
            return Calendar.current.date(from: components)!
        }()

        private let limitReferenceDate:Date = {
            let components = DateComponents(year: 2024, month: 7, day: 9)
            return Calendar.current.date(from: components)!
        }()
    }

    struct CheckAppPurchase:View {
        @Environment(Store.self) private var appStore
        @AppStorage(.Key.appPurchase) private var appPurchase:Date?

        var body: some View {
            VStack {
                if let appPurchase {
                    Text("\(appPurchase.monthYearDay)")
                        .font(.title)
                        .fontWeight(.bold)
                }
                Button {
                    Task {
                        appPurchase = await appStore.app_PurchaseDate
                    }
                } label: {
                    Label("Check Purchase", systemImage: "cart")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.blue)
            }
        }
    }
}

extension String {
    static let productID = "unlimited0"
}

#Preview {
    AppStoreLink()
}
