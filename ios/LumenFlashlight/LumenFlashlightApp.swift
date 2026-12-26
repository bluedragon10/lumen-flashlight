import SwiftUI

@main
struct LumenFlashlightApp: App {
    @StateObject private var engine = FlashlightEngine()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(engine)
                .preferredColorScheme(.dark)
        }
        .onChange(of: scenePhase) { newPhase in
            engine.handleScenePhaseChange(newPhase)
        }
    }
}
