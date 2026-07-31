import Foundation
import SwiftUI

@MainActor
final class TransitStore: ObservableObject {
    @Published private(set) var lines: [BusLine] = []
    @Published private(set) var stops: [BusStop] = []
    @Published var query: String = ""
    @Published var favorites: [FavoriteItem] = []
    @Published var cards: [IzmirimCard] = [
        IzmirimCard(name: "İzmirim Kartım", maskedNumber: "**** **** 3482", balance: 128.75)
    ]
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published private(set) var lastUpdated: Date?

    private let service: TransitServicing
    private var departureCache: [String: [DepartureSchedule]] = [:]

    init(service: TransitServicing = LiveTransitService()) {
        self.service = service
    }

    var filteredLines: [BusLine] {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return lines }
        return lines.filter { line in
            line.number.localizedCaseInsensitiveContains(query) ||
            line.title.localizedCaseInsensitiveContains(query) ||
            line.startStop.localizedCaseInsensitiveContains(query) ||
            line.endStop.localizedCaseInsensitiveContains(query) ||
            line.routeDescription.localizedCaseInsensitiveContains(query)
        }
    }

    var filteredStops: [BusStop] {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return stops }
        return stops.filter { stop in
            stop.name.localizedCaseInsensitiveContains(query) ||
            stop.code.localizedCaseInsensitiveContains(query) ||
            stop.district.localizedCaseInsensitiveContains(query) ||
            stop.lineNumbers.contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }

    func load(force: Bool = false) async {
        guard force || (lines.isEmpty && stops.isEmpty) else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            async let fetchedLines = service.fetchLines()
            async let fetchedStops = service.fetchStops()
            let (rawLines, stops) = try await (fetchedLines, fetchedStops)
            self.stops = stops
            self.lines = enrich(rawLines, with: stops)
            self.lastUpdated = .now
        } catch {
            errorMessage = "Canlı ESHOT verileri yüklenemedi: \(error.localizedDescription)"
        }
    }

    func arrivals(for stop: BusStop) async -> [Arrival] {
        do {
            return try await service.fetchArrivals(stopId: stop.id)
        } catch {
            errorMessage = "Canlı yaklaşan otobüs bilgileri alınamadı."
            return []
        }
    }

    func departures(for line: BusLine) async -> [DepartureSchedule] {
        if let cached = departureCache[line.number] { return cached }
        do {
            let departures = try await service.fetchDepartures(lineNumber: line.number)
            departureCache[line.number] = departures
            return departures
        } catch {
            errorMessage = "Canlı hareket saatleri alınamadı."
            return []
        }
    }

    func stops(for line: BusLine) -> [BusStop] {
        if !line.stopIds.isEmpty {
            return line.stopIds.compactMap { id in stops.first { $0.id == id } }
        }
        return stops.filter { $0.lineNumbers.contains(line.number) }
    }

    func line(number: String) -> BusLine? {
        lines.first { $0.number == number }
    }

    func isFavorite(id: String) -> Bool {
        favorites.contains { $0.id == id }
    }

    func toggleFavorite(_ item: FavoriteItem) {
        if let index = favorites.firstIndex(where: { $0.id == item.id }) {
            favorites.remove(at: index)
        } else {
            favorites.append(item)
        }
    }

    private func enrich(_ lines: [BusLine], with stops: [BusStop]) -> [BusLine] {
        var stopsByLine: [String: [String]] = [:]
        for stop in stops {
            for lineNumber in stop.lineNumbers {
                stopsByLine[lineNumber, default: []].append(stop.id)
            }
        }

        return lines.map { line in
            let stopIds = stopsByLine[line.number] ?? []
            return BusLine(
                id: line.id,
                number: line.number,
                title: line.title,
                startStop: line.startStop,
                endStop: line.endStop,
                colorHex: line.colorHex,
                firstDeparture: line.firstDeparture,
                lastDeparture: line.lastDeparture,
                frequencyMinutes: line.frequencyMinutes,
                stopIds: stopIds,
                routeDescription: line.routeDescription,
                note: line.note
            )
        }
    }
}
