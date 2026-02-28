import Foundation
import MapKit

struct Cinema: Identifiable {
    let id = UUID()
    let name: String
    let address: String
    let coordinate: CLLocationCoordinate2D
    let distanceMeters: CLLocationDistance

    var distanceText: String {
        if distanceMeters < 1000 {
            return "\(Int(distanceMeters)) m"
        }
        let km = distanceMeters / 1000
        return String(format: "%.1f km", km)
    }

    var mapsURL: URL {
        let query = "\(coordinate.latitude),\(coordinate.longitude)"
        return URL(string: "http://maps.apple.com/?daddr=\(query)")!
    }
}
