import SwiftData
import SwiftUI
import UserNotifications

@main
struct RemindMeToApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            TabView {
                CaptureView().tabItem { Label("Capture", systemImage: "plus.bubble") }
                ListView().tabItem { Label("List", systemImage: "checklist") }
                PlacesView().tabItem { Label("Places", systemImage: "mappin.and.ellipse") }
            }
            .tint(Color(red: 0.96, green: 0.38, blue: 0.31))  // coral: the app's one accent
            .fontDesign(.rounded)
        }
        .modelContainer(for: [Item.self, Place.self])
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    // Show reminders even while the app is open.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
