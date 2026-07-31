import SwiftUI

struct CardsView: View {
    @EnvironmentObject private var store: TransitStore
    @State private var showingTopUp = false
    @State private var amount: Decimal = 50

    var body: some View {
        NavigationStack {
            List {
                Section("İzmirim Kart") {
                    ForEach($store.cards) { $card in
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(card.name).font(.headline)
                                    Text(card.maskedNumber).font(.subheadline).foregroundStyle(.white.opacity(0.8))
                                }
                                Spacer()
                                Image(systemName: "tram.fill")
                                    .font(.title2)
                            }
                            Text(card.balance, format: .currency(code: "TRY"))
                                .font(.largeTitle.bold())
                            Text("Son güncelleme: \(card.lastUpdated.formatted(date: .abbreviated, time: .shortened))")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        .foregroundStyle(.white)
                        .padding(20)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                        .background(
                            LinearGradient(colors: [ESHOTStyle.blue, ESHOTStyle.cyan], startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
                        )
                    }
                }

                Section("İşlemler") {
                    Button { showingTopUp = true } label: {
                        Label("Bakiye yükle", systemImage: "plus.circle.fill")
                    }
                    Label("Kart hareketleri", systemImage: "list.bullet.rectangle")
                    Label("Bildirim ayarları", systemImage: "bell.badge")
                }

                Section("Bilgi") {
                    Text("Bu demo uygulamada kart ve ulaşım verileri örnek veri olarak gösterilir. Canlı ESHOT/İzmirim Kart servisleri bağlandığında aynı ekranlar gerçek verilerle çalışacak şekilde tasarlanmıştır.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Kartım")
            .sheet(isPresented: $showingTopUp) { topUpSheet }
        }
    }

    private var topUpSheet: some View {
        NavigationStack {
            Form {
                Section("Yüklenecek Tutar") {
                    Picker("Tutar", selection: $amount) {
                        Text("50 TL").tag(Decimal(50))
                        Text("100 TL").tag(Decimal(100))
                        Text("200 TL").tag(Decimal(200))
                    }
                    .pickerStyle(.segmented)
                }
                Section {
                    Button("Demo bakiye yükle") {
                        if !store.cards.isEmpty {
                            store.cards[0].balance += amount
                            store.cards[0].lastUpdated = .now
                        }
                        showingTopUp = false
                    }
                }
            }
            .navigationTitle("Bakiye Yükle")
            .toolbar { Button("Kapat") { showingTopUp = false } }
        }
    }
}
