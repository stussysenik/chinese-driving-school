import SwiftUI
import SwiftData

@main
struct CzechDriveApp: App {
    @State private var settings = AppSettings()
    private let modelContainer = PersistenceController.sharedContainer()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(settings)
                .appTheme(settings.theme)
                .modelContainer(modelContainer)
        }
    }
}
