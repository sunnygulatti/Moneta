import SwiftUI

@main
struct MonetaApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(store)
                .preferredColorScheme(store.preferences.appearance.colorScheme)
        }
    }
}
