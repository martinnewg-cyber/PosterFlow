import SwiftUI

@main
struct PosterFlowApp: App {
    @StateObject private var engine = PosterEngine()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(engine)
                .preferredColorScheme(.dark)
        }
    }
}
