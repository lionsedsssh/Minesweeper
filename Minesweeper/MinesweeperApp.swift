import SwiftUI

@main
struct MinesweeperApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        #if os(macOS)
        .defaultSize(width: 600, height: 700)
        #endif
    }
}
