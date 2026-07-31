import SwiftUI

struct LineDetailView: View {
    @EnvironmentObject private var store: TransitStore
    let line: BusLine
    @State private var direction: RouteDirection = .outbound
    @State private var departures: [DepartureSchedule] = []
    @State private var isLoadingDepartures = true

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        LineBadge(number: line.number, colorHex: line.colorHex)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(line.title).font(.title3.bold())
                            Text("\(line.startStop) - \(line.endStop)").foregroundStyle(.secondary)
                        }
                    }
                    Picker("Yön", selection: $direction) {
                        ForEach(RouteDirection.allCases) { direction in
                            Text(direction.rawValue).tag(direction)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding(.vertical, 6)
            }

            if !line.routeDescription.isEmpty || !line.note.isEmpty {
                Section("Güzergah Bilgisi") {
                    if !line.routeDescription.isEmpty {
                        Label(line.routeDescription, systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                    }
                    if !line.note.isEmpty {
                        Label(line.note, systemImage: "info.circle.fill")
                    }
                }
            }

            Section("Canlı Hareket Saatleri") {
                if isLoadingDepartures {
                    ProgressView("Hareket saatleri alınıyor...")
                } else if departures.isEmpty {
                    EmptyStateView(systemImage: "clock.badge.questionmark", title: "Saat bulunamadı", message: "Bu hat için açık veri kaynağında hareket saati bulunamadı.")
                } else {
                    ForEach(groupedDepartures, id: \.tariffID) { group in
                        DisclosureGroup(tariffTitle(group.tariffID)) {
                            ForEach(group.items) { departure in
                                DepartureRow(departure: departure, direction: direction)
                            }
                        }
                    }
                }
            }

            Section("Duraklar") {
                ForEach(displayedStops) { stop in
                    NavigationLink(destination: StopDetailView(stop: stop)) {
                        StopRow(stop: stop)
                    }
                }
            }
        }
        .navigationTitle("Hat \(line.number)")
        .toolbar {
            Button {
                store.toggleFavorite(FavoriteItem(id: line.id, kind: .line, title: "Hat \(line.number)", subtitle: line.title))
            } label: {
                Image(systemName: store.isFavorite(id: line.id) ? "star.fill" : "star")
            }
            .accessibilityLabel("Favori")
        }
        .task { await loadDepartures() }
        .refreshable { await loadDepartures(force: true) }
    }

    private var displayedStops: [BusStop] {
        let stops = store.stops(for: line)
        return direction == .outbound ? stops : Array(stops.reversed())
    }

    private var groupedDepartures: [(tariffID: Int, items: [DepartureSchedule])] {
        let grouped = Dictionary(grouping: departures, by: \.tariffId)
        return grouped.keys.sorted().map { tariffID in
            (tariffID, grouped[tariffID] ?? [])
        }
    }

    private func tariffTitle(_ id: Int) -> String {
        switch id {
        case 1: "Hafta İçi"
        case 2: "Cumartesi"
        case 3: "Pazar"
        default: "Tarife \(id)"
        }
    }

    private func loadDepartures(force: Bool = false) async {
        if !force, !departures.isEmpty { return }
        isLoadingDepartures = true
        departures = await store.departures(for: line)
        isLoadingDepartures = false
    }
}

struct DepartureRow: View {
    let departure: DepartureSchedule
    let direction: RouteDirection

    private var time: String {
        switch direction {
        case .outbound: departure.outboundTime ?? "-"
        case .inbound: departure.inboundTime ?? "-"
        }
    }

    private var isAccessible: Bool {
        direction == .outbound ? departure.outboundAccessible : departure.inboundAccessible
    }

    private var hasBikeRack: Bool {
        direction == .outbound ? departure.outboundBikeRack : departure.inboundBikeRack
    }

    private var isElectric: Bool {
        direction == .outbound ? departure.outboundElectric : departure.inboundElectric
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(time)
                .font(.headline.monospacedDigit())
                .frame(width: 64, alignment: .leading)
            HStack(spacing: 8) {
                if isAccessible { Label("Engelli", systemImage: "figure.roll").labelStyle(.iconOnly) }
                if hasBikeRack { Label("Bisiklet", systemImage: "bicycle").labelStyle(.iconOnly) }
                if isElectric { Label("Elektrikli", systemImage: "bolt.car.fill").labelStyle(.iconOnly) }
            }
            .foregroundStyle(ESHOTStyle.blue)
            Spacer()
        }
        .accessibilityElement(children: .combine)
    }
}
