import SwiftUI

struct StopDetailView: View {
    @EnvironmentObject private var store: TransitStore
    let stop: BusStop
    @State private var arrivals: [Arrival] = []
    @State private var isLoadingArrivals = true

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(stop.name).font(.title2.bold())
                    Text("Durak kodu #\(stop.code) • \(stop.district)")
                        .foregroundStyle(.secondary)
                    NavigationLink(destination: StopsMapView(stops: [stop])) {
                        Label("Haritada göster", systemImage: "map")
                    }
                }
                .padding(.vertical, 4)
            }

            Section("Yaklaşan Otobüsler") {
                if isLoadingArrivals {
                    ProgressView("Varışlar alınıyor...")
                } else if arrivals.isEmpty {
                    EmptyStateView(systemImage: "clock.badge.questionmark", title: "Varış yok", message: "Bu durak için şu anda veri bulunmuyor.")
                } else {
                    ForEach(arrivals) { arrival in
                        ArrivalRow(arrival: arrival, line: store.line(number: arrival.lineNumber))
                    }
                }
            }

            Section("Bu Duraktan Geçen Hatlar") {
                ForEach(stop.lineNumbers, id: \.self) { number in
                    if let line = store.line(number: number) {
                        NavigationLink(destination: LineDetailView(line: line)) {
                            LineRow(line: line)
                        }
                    }
                }
            }
        }
        .navigationTitle(stop.name)
        .toolbar {
            Button {
                store.toggleFavorite(FavoriteItem(id: stop.id, kind: .stop, title: stop.name, subtitle: "Durak #\(stop.code)"))
            } label: {
                Image(systemName: store.isFavorite(id: stop.id) ? "star.fill" : "star")
            }
            .accessibilityLabel("Favori")
        }
        .task { await refreshArrivals() }
        .refreshable { await refreshArrivals() }
    }

    private func refreshArrivals() async {
        isLoadingArrivals = true
        arrivals = await store.arrivals(for: stop)
        isLoadingArrivals = false
    }
}

struct ArrivalRow: View {
    let arrival: Arrival
    let line: BusLine?

    var body: some View {
        HStack(spacing: 12) {
            LineBadge(number: arrival.lineNumber, colorHex: line?.colorHex ?? "0E7AFE")
            VStack(alignment: .leading, spacing: 4) {
                Text(arrival.destination).font(.headline)
                HStack(spacing: 8) {
                    if let vehicleId = arrival.vehicleId {
                        Text("Araç #\(vehicleId)")
                    }
                    if arrival.isAccessible {
                        Label("Erişilebilir", systemImage: "figure.roll")
                            .labelStyle(.titleAndIcon)
                    }
                    if arrival.hasBikeRack {
                        Label("Bisiklet", systemImage: "bicycle")
                            .labelStyle(.titleAndIcon)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer()
            Text(arrival.displayTime)
                .font(.headline.monospacedDigit())
                .foregroundStyle(arrival.minutes <= 4 ? .green : .primary)
        }
        .padding(.vertical, 4)
    }
}
