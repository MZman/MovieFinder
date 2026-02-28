import CoreLocation
import Foundation
import MapKit

@MainActor
final class CinemaFinderViewModel: NSObject, ObservableObject {
    @Published private(set) var cinemas: [Cinema] = []
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    private let locationManager = CLLocationManager()
    private var currentLocation: CLLocation?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func start() {
        let status = locationManager.authorizationStatus
        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            locationManager.requestLocation()
        case .denied, .restricted:
            errorMessage = "Standortzugriff ist deaktiviert. Bitte in den iOS-Einstellungen aktivieren."
        @unknown default:
            errorMessage = "Unbekannter Standortstatus."
        }
    }

    func refresh() {
        start()
    }

    private func searchCinemas(near location: CLLocation) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "Kino"
        request.region = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: 25000,
            longitudinalMeters: 25000
        )

        do {
            let response = try await MKLocalSearch(request: request).start()

            let items = response.mapItems.map { item in
                let name = item.name ?? "Unbekanntes Kino"
                let address = item.placemark.title ?? "Keine Adresse"
                let coordinate = item.placemark.coordinate
                let distance = location.distance(from: CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude))
                return Cinema(name: name, address: address, coordinate: coordinate, distanceMeters: distance)
            }

            cinemas = items
                .sorted { $0.distanceMeters < $1.distanceMeters }
                .prefix(20)
                .map { $0 }

            if cinemas.isEmpty {
                errorMessage = "In deiner Nähe wurden keine Kinos gefunden."
            }
        } catch {
            errorMessage = "Kinos konnten nicht geladen werden: \(error.localizedDescription)"
        }
    }
}

extension CinemaFinderViewModel: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            start()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }

        Task { @MainActor in
            currentLocation = location
            await searchCinemas(near: location)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            errorMessage = "Standort konnte nicht bestimmt werden: \(error.localizedDescription)"
        }
    }
}
