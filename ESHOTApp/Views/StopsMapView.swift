import SwiftUI
import MapKit

struct StopsMapView: View {
    let stops: [BusStop]
    @State private var position: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 38.4237, longitude: 27.1428),
            span: MKCoordinateSpan(latitudeDelta: 0.25, longitudeDelta: 0.25)
        )
    )

    var body: some View {
        Map(position: $position) {
            ForEach(stops) { stop in
                Annotation(stop.name, coordinate: stop.coordinate) {
                    VStack(spacing: 2) {
                        Image(systemName: "bus.fill")
                            .foregroundStyle(.white)
                            .padding(8)
                            .background(ESHOTStyle.blue, in: Circle())
                        Text(stop.code)
                            .font(.caption2.bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.thinMaterial, in: Capsule())
                    }
                }
            }
        }
        .navigationTitle("Durak Haritası")
        .navigationBarTitleDisplayMode(.inline)
    }
}
