import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var ctx
    @Query private var services: [Service]
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            AgendaView()
                .tabItem { Label("Agenda",   systemImage: "calendar") }
                .tag(0)

            ClientsListView()
                .tabItem { Label("Clientes", systemImage: "person.2") }
                .tag(1)

            ServicesListView()
                .tabItem { Label("Serviços", systemImage: "sparkles") }
                .tag(2)

            DashboardView()
                .tabItem { Label("Resumo",   systemImage: "chart.bar.fill") }
                .tag(3)

            SettingsView()
                .tabItem { Label("Ajustes",  systemImage: "gearshape") }
                .tag(4)
        }
        .tint(Color(hex: "#C27BA0"))
        .onAppear { if services.isEmpty { seedDefaults() } }
    }

    private func seedDefaults() {
        let items: [(String, Double, Int, String)] = [
            ("Design de Sobrancelha", 80,  45,  "#C9748A"),
            ("Micropigmentação",      350, 180, "#9B59B6"),
            ("Depilação com Cera",    60,  30,  "#E67E22"),
            ("Brow Lamination",       120, 60,  "#16A085"),
            ("Henna de Sobrancelha",  50,  30,  "#8B6914"),
        ]
        for (i, (name, price, dur, color)) in items.enumerated() {
            ctx.insert(Service(name: name, defaultPrice: price,
                               durationMinutes: dur, colorHex: color, sortOrder: i))
        }
    }
}
