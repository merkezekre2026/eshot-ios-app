import SwiftUI

@main
struct ESHOTApp: App {
    @StateObject private var store = TransitStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
