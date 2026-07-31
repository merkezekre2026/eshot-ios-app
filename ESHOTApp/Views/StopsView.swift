import SwiftUI

struct StopsView: View {
    @EnvironmentObject private var store: TransitStore

    var body: some View {
        NavigationStack {
            List {
                if store.isLoading {
                    ProgressView("Duraklar yükleniyor...")
                } else if store.filteredStops.isEmpty {
                    EmptyStateView(systemImage: "mappin.slash", title: "Durak bulunamadı", message: "Durak adı, kodu veya ilçe ile arama yapabilirsin.")
                } else {
                    ForEach(store.filteredStops) { stop in
                        NavigationLink(destination: StopDetailView(stop: stop)) {
                            StopRow(stop: stop)
                        }
                    }
                }
            }
            .searchable(text: $store.query, prompt: "Durak adı, kodu veya ilçe ara")
            .navigationTitle("Duraklar")
            .toolbar {
                NavigationLink(destination: StopsMapView(stops: store.stops)) {
                    Image(systemName: "map")
                }
                .accessibilityLabel("Harita")
            }
        }
    }
}

struct StopRow: View {
    let stop: BusStop

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "mappin.circle.fill")
                .font(.title2)
                .foregroundStyle(ESHOTStyle.blue)
                .frame(width: 36)
            VStack(alignment: .leading, spacing: 4) {
                Text(stop.name).font(.headline)
                Text("#\(stop.code) • \(stop.district)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(stop.lineNumbers.map { "Hat \($0)" }.joined(separator: ", "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
