import CoreLocation
import UserNotifications

/// Time and arrival notifications, using the iPhone's own scheduler. They show on Apple Watch too.
enum Alerts {
    static func ask() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }

    static func schedule(_ item: Item, place: Place?) {
        cancel(item)
        guard !item.done else { return }
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = item.text
        content.body = item.details
        content.sound = .default

        if let due = item.due, due > .now {
            let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: due)
            center.add(UNNotificationRequest(identifier: "\(item.id)-time", content: content,
                                             trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)))
        }
        // shortcut: iOS watches about 20 places at once per app, so only the first ~20 open arrival reminders fire; queue the rest if people hit it.
        if let place {
            let region = CLCircularRegion(center: CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude),
                                          radius: 150, identifier: "\(item.id)-place")
            region.notifyOnEntry = true
            region.notifyOnExit = false
            center.add(UNNotificationRequest(identifier: region.identifier, content: content,
                                             trigger: UNLocationNotificationTrigger(region: region, repeats: false)))
        }
    }

    static func cancel(_ item: Item) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["\(item.id)-time", "\(item.id)-place"])
    }
}

/// Asks for "while using" location and reports where the phone is.
@Observable final class Locator: NSObject, CLLocationManagerDelegate {
    @ObservationIgnored private let manager = CLLocationManager()
    var here: CLLocationCoordinate2D?

    override init() {
        super.init()
        manager.delegate = self
    }

    func start() {
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        here = locations.last?.coordinate
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}
