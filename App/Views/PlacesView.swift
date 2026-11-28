import MapKit
import SwiftData
import SwiftUI

struct PlacesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Place.name) private var places: [Place]
    @State private var adding = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(places) { Label($0.name, systemImage: "mappin") }
                    .onDelete { offsets in offsets.forEach { context.delete(places[$0]) } }
            }
            .overlay {
                if places.isEmpty {
                    ContentUnavailableView("No places yet", systemImage: "mappin.slash",
                                           description: Text("Save Home, Work or School, then say “when I get to work”."))
                }
            }
            .navigationTitle("Places")
            .toolbar {
                Button { adding = true } label: { Label("Add place", systemImage: "plus") }
            }
            .sheet(isPresented: $adding) { AddPlaceView() }
        }
    }
}

struct AddPlaceView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var locator = Locator()
    @State private var name = ""
    @State private var pin: CLLocationCoordinate2D?
    @State private var camera: MapCameraPosition = .userLocation(fallback: .automatic)

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                TextField("Name, like Home or School", text: $name)
                    .textFieldStyle(.roundedBorder)
                HStack {
                    ForEach(["Home", "Work", "School", "Gym"], id: \.self) { suggestion in
                        Button(suggestion) { name = suggestion }.buttonStyle(.bordered).controlSize(.small)
                    }
                }
                MapReader { proxy in
                    Map(position: $camera) {
                        UserAnnotation()
                        if let pin { Marker(name.isEmpty ? "New place" : name, coordinate: pin) }
                    }
                    .onTapGesture { point in pin = proxy.convert(point, from: .local) }
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .accessibilityLabel("Map. Tap to drop a pin.")

                Button("Use where I am now") {
                    pin = locator.here
                    if let here = locator.here {
                        camera = .region(MKCoordinateRegion(center: here, latitudinalMeters: 500, longitudinalMeters: 500))
                    }
                }
                .disabled(locator.here == nil)
                Text("Or tap the map to drop a pin.").font(.footnote).foregroundStyle(.secondary)
            }
            .padding()
            .navigationTitle("New place")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let pin {
                            context.insert(Place(name: name.trimmingCharacters(in: .whitespaces),
                                                 latitude: pin.latitude, longitude: pin.longitude))
                        }
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || pin == nil)
                }
            }
            .onAppear { locator.start() }
        }
    }
}
