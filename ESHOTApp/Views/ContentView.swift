import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: TransitStore

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Ana Sayfa", systemImage: "house.fill") }

            LinesView()
                .tabItem { Label("Hatlar", systemImage: "bus.fill") }

            StopsView()
                .tabItem { Label("Duraklar", systemImage: "mappin.and.ellipse") }

            CardsView()
                .tabItem { Label("Kart", systemImage: "creditcard.fill") }
        }
        .tint(ESHOTStyle.blue)
        .task { await store.load() }
        .alert("Uyarı", isPresented: Binding(get: { store.errorMessage != nil }, set: { _ in store.errorMessage = nil })) {
            Button("Tamam", role: .cancel) { store.errorMessage = nil }
        } message: {
            Text(store.errorMessage ?? "")
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(TransitStore())
}
