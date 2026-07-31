import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: TransitStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    hero
                    quickActions
                    favorites
                    nearbyStops
                }
                .padding()
            }
            .background(ESHOTStyle.background)
            .navigationTitle("ESHOT")
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("İzmir ulaşımı cebinde", systemImage: "location.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white.opacity(0.9))
            Text("Otobüs saatleri, durak varışları ve İzmirim Kart bilgilerine hızlı eriş.")
                .font(.title2.bold())
                .foregroundStyle(.white)
            HStack(spacing: 12) {
                metric(title: "Aktif hat", value: "\(store.lines.count)")
                metric(title: "Durak", value: "\(store.stops.count)")
                metric(title: "Favori", value: "\(store.favorites.count)")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [ESHOTStyle.blue, ESHOTStyle.cyan], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
    }

    private func metric(title: String, value: String) -> some View {
        VStack(alignment: .leading) {
            Text(value).font(.title3.bold())
            Text(title).font(.caption)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hızlı İşlemler").font(.headline)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                NavigationLink(destination: LinesView()) { actionCard("Hat ara", "bus", "Sefer saatleri") }
                NavigationLink(destination: StopsView()) { actionCard("Durak ara", "magnifyingglass", "Anlık varış") }
                NavigationLink(destination: CardsView()) { actionCard("Bakiye", "creditcard", "Kart bilgisi") }
                NavigationLink(destination: StopsMapView(stops: store.stops)) { actionCard("Harita", "map", "Yakındaki duraklar") }
            }
        }
    }

    private func actionCard(_ title: String, _ icon: String, _ subtitle: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(ESHOTStyle.blue)
                .frame(width: 38, height: 38)
                .background(ESHOTStyle.blue.opacity(0.1), in: Circle())
            VStack(alignment: .leading) {
                Text(title).font(.subheadline.bold()).foregroundStyle(.primary)
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var favorites: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Favoriler").font(.headline)
            if store.favorites.isEmpty {
                Text("Hat veya durak detayından yıldız ikonuna dokunarak favori ekleyebilirsin.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            } else {
                ForEach(store.favorites) { item in
                    HStack {
                        Image(systemName: item.kind == .line ? "bus.fill" : "mappin.circle.fill")
                            .foregroundStyle(ESHOTStyle.blue)
                        VStack(alignment: .leading) {
                            Text(item.title).font(.subheadline.bold())
                            Text(item.subtitle).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
        }
    }

    private var nearbyStops: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Öne Çıkan Duraklar").font(.headline)
                Spacer()
                NavigationLink("Haritada gör", destination: StopsMapView(stops: store.stops))
                    .font(.caption.bold())
            }
            ForEach(store.stops.prefix(4)) { stop in
                NavigationLink(destination: StopDetailView(stop: stop)) {
                    StopRow(stop: stop)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
