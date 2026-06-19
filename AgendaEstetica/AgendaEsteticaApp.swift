import SwiftUI
import SwiftData

@main
struct AgendaEsteticaApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Client.self, Service.self, Appointment.self])
    }
}
