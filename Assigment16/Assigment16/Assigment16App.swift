import SwiftUI
import SwiftData

@main
struct Assigment16App: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Person.self, Event.self])
    }
}
