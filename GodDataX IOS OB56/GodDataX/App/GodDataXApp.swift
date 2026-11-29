import SwiftUI

@main
struct GodDataXApp: App {
    init() {
        URLCache.shared.removeAllCachedResponses()
        AppFont.registerFonts()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}
