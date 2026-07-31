import Foundation

protocol TransitServicing {
    func fetchLines() async throws -> [BusLine]
    func fetchStops() async throws -> [BusStop]
    func fetchArrivals(stopId: String) async throws -> [Arrival]
    func fetchDepartures(lineNumber: String) async throws -> [DepartureSchedule]
}

struct LiveTransitService: TransitServicing {
    private let session: URLSession
    private let decoder = JSONDecoder()

    private enum ResourceID {
        static let lines = "bd6c84f8-49ba-4cf4-81f8-81a0fbb5caa3"
        static let stops = "0c791266-a2e4-4f14-82b8-9a9b102fbf94"
        static let departures = "c6fa6046-f755-47d7-b69e-db6bb06a8b5a"
    }

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchLines() async throws -> [BusLine] {
        let response: CKANResponse<LineRecord> = try await fetchCKAN(resourceID: ResourceID.lines, limit: 5_000)
        return response.result.records.map { record in
            BusLine(
                id: "line-\(record.lineNumber)",
                number: record.lineNumber,
                title: record.name.normalizedTitle,
                startStop: record.start.normalizedTitle,
                endStop: record.end.normalizedTitle,
                colorHex: Self.color(for: record.lineNumber),
                firstDeparture: "Detayda",
                lastDeparture: "Detayda",
                frequencyMinutes: 0,
                stopIds: [],
                routeDescription: record.routeDescription.normalizedTitle,
                note: record.note.normalizedTitle
            )
        }
        .sorted { $0.number.localizedStandardCompare($1.number) == .orderedAscending }
    }

    func fetchStops() async throws -> [BusStop] {
        let response: CKANResponse<StopRecord> = try await fetchCKAN(resourceID: ResourceID.stops, limit: 20_000)
        return response.result.records.compactMap { record in
            guard record.latitude != 0, record.longitude != 0 else { return nil }
            return BusStop(
                id: "stop-\(record.stopID)",
                code: record.stopID,
                name: record.name.normalizedTitle,
                district: "İzmir",
                latitude: record.latitude,
                longitude: record.longitude,
                lineNumbers: record.lineNumbers
            )
        }
        .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    func fetchArrivals(stopId: String) async throws -> [Arrival] {
        let rawStopId = stopId.replacingOccurrences(of: "stop-", with: "")
        let url = try makeURL("https://openapi.izmir.bel.tr/api/iztek/duragayaklasanotobusler/\(rawStopId)")
        let records: [ApproachingBusRecord] = try await fetch(url: url)
        return records.map { record in
            Arrival(
                lineNumber: record.lineNumber,
                destination: record.lineName.normalizedTitle,
                minutes: record.remainingStops.map { max(1, $0 * 2) },
                remainingStops: record.remainingStops,
                vehicleId: record.busID.map(String.init),
                isAccessible: record.accessible,
                hasBikeRack: record.hasBikeRack,
                latitude: record.latitude,
                longitude: record.longitude
            )
        }
        .sorted { ($0.remainingStops ?? Int.max) < ($1.remainingStops ?? Int.max) }
    }

    func fetchDepartures(lineNumber: String) async throws -> [DepartureSchedule] {
        let filters: String
        if Int(lineNumber) != nil {
            filters = "{\"HAT_NO\":\(lineNumber)}"
        } else {
            filters = "{\"HAT_NO\":\"\(lineNumber)\"}"
        }
        let response: CKANResponse<DepartureRecord> = try await fetchCKAN(resourceID: ResourceID.departures, limit: 1_000, filters: filters)
        return response.result.records.map { record in
            DepartureSchedule(
                sequence: record.sequence,
                outboundTime: record.outboundTime.nilIfBlank,
                inboundTime: record.inboundTime.nilIfBlank,
                tariffId: record.tariffID,
                outboundAccessible: record.outboundAccessible,
                inboundAccessible: record.inboundAccessible,
                outboundBikeRack: record.outboundBikeRack,
                inboundBikeRack: record.inboundBikeRack,
                outboundElectric: record.outboundElectric,
                inboundElectric: record.inboundElectric
            )
        }
        .sorted { $0.sequence < $1.sequence }
    }

    private func fetchCKAN<T: Decodable>(resourceID: String, limit: Int, filters: String? = nil) async throws -> CKANResponse<T> {
        var components = URLComponents(string: "https://acikveri.bizizmir.com/api/3/action/datastore_search")!
        var items = [
            URLQueryItem(name: "resource_id", value: resourceID),
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let filters { items.append(URLQueryItem(name: "filters", value: filters)) }
        components.queryItems = items
        guard let url = components.url else { throw TransitServiceError.invalidURL }
        return try await fetch(url: url)
    }

    private func fetch<T: Decodable>(url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("ESHOTApp/1.0", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 30

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, 200..<300 ~= httpResponse.statusCode else {
            throw TransitServiceError.badResponse
        }
        return try decoder.decode(T.self, from: data)
    }

    private func makeURL(_ string: String) throws -> URL {
        guard let url = URL(string: string) else { throw TransitServiceError.invalidURL }
        return url
    }

    private static func color(for lineNumber: String) -> String {
        let palette = ["0E7AFE", "10B981", "F97316", "8B5CF6", "EF4444", "111827", "0891B2", "DB2777"]
        let value = Int(lineNumber.filter(\.isNumber)) ?? abs(lineNumber.hashValue)
        return palette[abs(value) % palette.count]
    }
}

enum TransitServiceError: LocalizedError {
    case invalidURL
    case badResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL: "Servis adresi oluşturulamadı."
        case .badResponse: "Servisten geçersiz yanıt alındı."
        }
    }
}

private struct CKANResponse<Record: Decodable>: Decodable {
    let success: Bool
    let result: CKANResult<Record>
}

private struct CKANResult<Record: Decodable>: Decodable {
    let records: [Record]
}

private struct LineRecord: Decodable {
    let lineNumber: String
    let name: String
    let routeDescription: String
    let note: String
    let start: String
    let end: String

    enum CodingKeys: String, CodingKey {
        case lineNumber = "HAT_NO"
        case name = "HAT_ADI"
        case routeDescription = "GUZERGAH_ACIKLAMA"
        case note = "ACIKLAMA"
        case start = "HAT_BASLANGIC"
        case end = "HAT_BITIS"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        lineNumber = try container.decodeFlexibleString(forKey: .lineNumber)
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        routeDescription = try container.decodeIfPresent(String.self, forKey: .routeDescription) ?? ""
        note = try container.decodeIfPresent(String.self, forKey: .note) ?? ""
        start = try container.decodeIfPresent(String.self, forKey: .start) ?? ""
        end = try container.decodeIfPresent(String.self, forKey: .end) ?? ""
    }
}

private struct StopRecord: Decodable {
    let stopID: String
    let name: String
    let latitude: Double
    let longitude: Double
    let lineNumbers: [String]

    enum CodingKeys: String, CodingKey {
        case stopID = "DURAK_ID"
        case name = "DURAK_ADI"
        case latitude = "ENLEM"
        case longitude = "BOYLAM"
        case lineNumbers = "DURAKTAN_GECEN_HATLAR"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        stopID = try container.decodeFlexibleString(forKey: .stopID)
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        latitude = try container.decodeFlexibleDouble(forKey: .latitude)
        longitude = try container.decodeFlexibleDouble(forKey: .longitude)
        let rawLines = try container.decodeIfPresent(String.self, forKey: .lineNumbers) ?? ""
        lineNumbers = rawLines
            .replacingOccurrences(of: ",", with: "-")
            .split(separator: "-")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}

private struct DepartureRecord: Decodable {
    let tariffID: Int
    let outboundTime: String
    let inboundTime: String
    let sequence: Int
    let outboundAccessible: Bool
    let inboundAccessible: Bool
    let outboundBikeRack: Bool
    let inboundBikeRack: Bool
    let outboundElectric: Bool
    let inboundElectric: Bool

    enum CodingKeys: String, CodingKey {
        case tariffID = "TARIFE_ID"
        case outboundTime = "GIDIS_SAATI"
        case inboundTime = "DONUS_SAATI"
        case sequence = "SIRA"
        case outboundAccessible = "GIDIS_ENGELLI_DESTEGI"
        case inboundAccessible = "DONUS_ENGELLI_DESTEGI"
        case outboundBikeRack = "BISIKLETLI_GIDIS"
        case inboundBikeRack = "BISIKLETLI_DONUS"
        case outboundElectric = "GIDIS_ELEKTRIKLI_OTOBUS"
        case inboundElectric = "DONUS_ELEKTRIKLI_OTOBUS"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        tariffID = try container.decodeFlexibleInt(forKey: .tariffID)
        outboundTime = try container.decodeIfPresent(String.self, forKey: .outboundTime) ?? ""
        inboundTime = try container.decodeIfPresent(String.self, forKey: .inboundTime) ?? ""
        sequence = try container.decodeFlexibleInt(forKey: .sequence)
        outboundAccessible = try container.decodeFlexibleBool(forKey: .outboundAccessible)
        inboundAccessible = try container.decodeFlexibleBool(forKey: .inboundAccessible)
        outboundBikeRack = try container.decodeFlexibleBool(forKey: .outboundBikeRack)
        inboundBikeRack = try container.decodeFlexibleBool(forKey: .inboundBikeRack)
        outboundElectric = try container.decodeFlexibleBool(forKey: .outboundElectric)
        inboundElectric = try container.decodeFlexibleBool(forKey: .inboundElectric)
    }
}

private struct ApproachingBusRecord: Decodable {
    let remainingStops: Int?
    let direction: Int?
    let longitude: Double?
    let latitude: Double?
    let hasBikeRack: Bool
    let accessible: Bool
    let lineNumber: String
    let lineName: String
    let busID: Int?

    enum CodingKeys: String, CodingKey {
        case remainingStops = "KalanDurakSayisi"
        case direction = "HattinYonu"
        case longitude = "KoorY"
        case latitude = "KoorX"
        case hasBikeRack = "BisikletAparatliMi"
        case accessible = "EngelliMi"
        case lineNumber = "HatNumarasi"
        case lineName = "HatAdi"
        case busID = "OtobusId"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        remainingStops = try container.decodeFlexibleOptionalInt(forKey: .remainingStops)
        direction = try container.decodeFlexibleOptionalInt(forKey: .direction)
        longitude = try container.decodeFlexibleOptionalDouble(forKey: .longitude)
        latitude = try container.decodeFlexibleOptionalDouble(forKey: .latitude)
        hasBikeRack = try container.decodeFlexibleBool(forKey: .hasBikeRack)
        accessible = try container.decodeFlexibleBool(forKey: .accessible)
        lineNumber = try container.decodeFlexibleString(forKey: .lineNumber)
        lineName = try container.decodeIfPresent(String.self, forKey: .lineName) ?? ""
        busID = try container.decodeFlexibleOptionalInt(forKey: .busID)
    }
}

private extension KeyedDecodingContainer {
    func decodeFlexibleString(forKey key: Key) throws -> String {
        if let value = try? decode(String.self, forKey: key) { return value }
        if let value = try? decode(Int.self, forKey: key) { return String(value) }
        if let value = try? decode(Double.self, forKey: key) { return String(Int(value)) }
        return ""
    }

    func decodeFlexibleInt(forKey key: Key) throws -> Int {
        try decodeFlexibleOptionalInt(forKey: key) ?? 0
    }

    func decodeFlexibleOptionalInt(forKey key: Key) throws -> Int? {
        if let value = try? decode(Int.self, forKey: key) { return value }
        if let value = try? decode(Double.self, forKey: key) { return Int(value) }
        if let value = try? decode(String.self, forKey: key) { return Int(value.trimmingCharacters(in: .whitespacesAndNewlines)) }
        return nil
    }

    func decodeFlexibleDouble(forKey key: Key) throws -> Double {
        try decodeFlexibleOptionalDouble(forKey: key) ?? 0
    }

    func decodeFlexibleOptionalDouble(forKey key: Key) throws -> Double? {
        if let value = try? decode(Double.self, forKey: key) { return value }
        if let value = try? decode(Int.self, forKey: key) { return Double(value) }
        if let value = try? decode(String.self, forKey: key) {
            return Double(value.replacingOccurrences(of: ",", with: "."))
        }
        return nil
    }

    func decodeFlexibleBool(forKey key: Key) throws -> Bool {
        if let value = try? decode(Bool.self, forKey: key) { return value }
        if let value = try? decode(String.self, forKey: key) {
            return ["true", "1", "evet", "yes"].contains(value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased())
        }
        if let value = try? decode(Int.self, forKey: key) { return value == 1 }
        return false
    }
}

private extension String {
    var nilIfBlank: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    var normalizedTitle: String {
        trimmingCharacters(in: .whitespacesAndNewlines).localizedCapitalized
    }
}

struct MockTransitService: TransitServicing {
    private let live = LiveTransitService()

    func fetchLines() async throws -> [BusLine] { try await live.fetchLines() }
    func fetchStops() async throws -> [BusStop] { try await live.fetchStops() }
    func fetchArrivals(stopId: String) async throws -> [Arrival] { try await live.fetchArrivals(stopId: stopId) }
    func fetchDepartures(lineNumber: String) async throws -> [DepartureSchedule] { try await live.fetchDepartures(lineNumber: lineNumber) }
}
