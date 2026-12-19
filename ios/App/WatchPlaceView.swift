import SwiftUI
import MapKit
import CoreLocation

// iOS 15 replacement for ContentUnavailableView
struct EmptyPlaceholderView<Content: View>: View {
    let title: String
    let systemImage: String
    let description: String
    @ViewBuilder let content: Content

    init(title: String, systemImage: String, description: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.systemImage = systemImage
        self.description = description
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage).font(.title2).foregroundStyle(.secondary)
            Text(title).font(.headline).foregroundStyle(.secondary)
            Text(description).font(.subheadline).foregroundStyle(.secondary)
        }
        .padding()
    }
}

// iOS 15 replacement for Map in WatchPlaceView
struct MKMapViewPlaceView: UIViewRepresentable {
    let center: CLLocationCoordinate2D
    let latitudinalMeters: CLLocationDistance
    let longitudinalMeters: CLLocationDistance

    func makeUIView(context: Context) -> MKMapView {
        MKMapView()
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        let region = MKCoordinateRegion(
            center: center,
            latitudinalMeters: latitudinalMeters,
            longitudinalMeters: longitudinalMeters
        )
        map.setRegion(region, animated: true)

        map.removeOverlays(map.overlays)
        map.removeAnnotations(map.annotations)

        let circle = MKCircle(center: center, radius: max(latitudinalMeters, 10))
        map.addOverlay(circle)

        let annotation = MKPointAnnotation()
        annotation.coordinate = center
        annotation.title = "Watch"
        map.addAnnotation(annotation)
    }
}

extension MKMapViewPlaceView: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        if let circle = overlay as? MKCircle {
            let renderer = MKCircleRenderer(circle: circle)
            renderer.fillColor = UIColor.blue.withAlphaComponent(0.15)
            renderer.strokeColor = UIColor.blue
            renderer.lineWidth = 1
            return renderer
        }
        return MKOverlayRenderer()
    }
}
