import Foundation
import CoreLocation

enum RouteDirection: String, Codable, CaseIterable, Identifiable {
    case outbound = "Gidiş"
    case inbound = "Dönüş"

    var id: String { rawValue }
}

struct BusLine: Identifiable, Codable, Hashable {
    let id: String
    let number: String
    let title: String
    let startStop: String
    let endStop: String
    let colorHex: String
    let firstDeparture: String
    let lastDeparture: String
    let frequencyMinutes: Int
    let stopIds: [String]
    let routeDescription: String
    let note: String

    var displayName: String { "\(number) • \(title)" }
}

struct BusStop: Identifiable, Codable, Hashable {
    let id: String
    let code: String
    let name: String
    let district: String
    let latitude: Double
    let longitude: Double
    let lineNumbers: [String]

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct Arrival: Identifiable, Codable, Hashable {
    let id: UUID
    let lineNumber: String
    let destination: String
    let minutes: Int?
    let remainingStops: Int?
    let vehiclePlate: String
    let vehicleId: String?
    let isAccessible: Bool
    let hasBikeRack: Bool
    let latitude: Double?
    let longitude: Double?

    init(
        id: UUID = UUID(),
        lineNumber: String,
        destination: String,
        minutes: Int? = nil,
        remainingStops: Int? = nil,
        vehiclePlate: String = "",
        vehicleId: String? = nil,
        isAccessible: Bool,
        hasBikeRack: Bool = false,
        latitude: Double? = nil,
        longitude: Double? = nil
    ) {
        self.id = id
        self.lineNumber = lineNumber
        self.destination = destination
        self.minutes = minutes
        self.remainingStops = remainingStops
        self.vehiclePlate = vehiclePlate
        self.vehicleId = vehicleId
        self.isAccessible = isAccessible
        self.hasBikeRack = hasBikeRack
        self.latitude = latitude
        self.longitude = longitude
    }

    var displayTime: String {
        if let minutes { return minutes == 0 ? "Durakta" : "~\(minutes) dk" }
        if let remainingStops { return "\(remainingStops) durak" }
        return "Yaklaşıyor"
    }
}

struct DepartureSchedule: Identifiable, Codable, Hashable {
    let id: UUID
    let sequence: Int
    let outboundTime: String?
    let inboundTime: String?
    let tariffId: Int
    let outboundAccessible: Bool
    let inboundAccessible: Bool
    let outboundBikeRack: Bool
    let inboundBikeRack: Bool
    let outboundElectric: Bool
    let inboundElectric: Bool

    init(
        id: UUID = UUID(),
        sequence: Int,
        outboundTime: String?,
        inboundTime: String?,
        tariffId: Int,
        outboundAccessible: Bool,
        inboundAccessible: Bool,
        outboundBikeRack: Bool,
        inboundBikeRack: Bool,
        outboundElectric: Bool,
        inboundElectric: Bool
    ) {
        self.id = id
        self.sequence = sequence
        self.outboundTime = outboundTime
        self.inboundTime = inboundTime
        self.tariffId = tariffId
        self.outboundAccessible = outboundAccessible
        self.inboundAccessible = inboundAccessible
        self.outboundBikeRack = outboundBikeRack
        self.inboundBikeRack = inboundBikeRack
        self.outboundElectric = outboundElectric
        self.inboundElectric = inboundElectric
    }
}

struct FavoriteItem: Identifiable, Codable, Hashable {
    enum Kind: String, Codable {
        case line
        case stop
    }

    let id: String
    let kind: Kind
    let title: String
    let subtitle: String
}

struct IzmirimCard: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var maskedNumber: String
    var balance: Decimal
    var lastUpdated: Date

    init(id: UUID = UUID(), name: String, maskedNumber: String, balance: Decimal, lastUpdated: Date = .now) {
        self.id = id
        self.name = name
        self.maskedNumber = maskedNumber
        self.balance = balance
        self.lastUpdated = lastUpdated
    }
}
