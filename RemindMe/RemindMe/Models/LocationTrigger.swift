//
//  LocationTrigger.swift
//  RemindMe
//

import Foundation
import CoreLocation

/// Fires a reminder on arrival or departure from a geofenced region.
struct LocationTrigger: Codable, Hashable {
    enum Direction: String, Codable, CaseIterable, Identifiable {
        case onArrival, onDeparture
        var id: String { rawValue }

        var title: String {
            switch self {
            case .onArrival: return "When I arrive"
            case .onDeparture: return "When I leave"
            }
        }
    }

    var latitude: Double
    var longitude: Double
    var radius: Double = 150
    var label: String = ""
    var direction: Direction = .onArrival

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
