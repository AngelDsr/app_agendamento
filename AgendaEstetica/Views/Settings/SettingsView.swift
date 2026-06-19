import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var ctx
    @Query private var appointments: [Appointment]
    @Query private var clients:      [Client]
    @Query private var services:     [Service]

    @AppStorage("notificationsEnabled")    private var notificationsEnabled    = false
    @AppStorage("defaultReminderMinutes")  private var defaultReminderMinutes  = 60

    @StateObject private var notif = NotificationManager.shared

    @State private var showImport       = false
    @State private var showDeleteAlert  = false

    var body: some View {
        NavigationStack {
            Form {
                // MARK: — Notifications
                Section("Notificações") {
                    Toggle("Ativar lembretes", isOn: $notificationsEnabled)
                        .onChange(of: notificationsEnabled) { _, on in
                            if on {
                                Task { await notif.requestAuthorization() }
                            }
                        }

                    if notificationsEnabled {
                        Picker("Lembrete padrão", selection: $defaultReminderMinutes) {
                            Text("15 minutos").tag(15)
                            Text("30 minutos").tag(30)
                            Text("1 hora").tag(60)
                            Text("2 horas").tag(120)
                            Text("1 dia antes").tag(1440)
                        }
                        .pickerStyle(.menu)

                        if !notif.authorized {
                            Label("Permissão negada — habilite nas Configurações do iPhone",
                                  systemImage: "bell.slash")
                                .font(.caption).foregroundColor(.orange)
                        }
                    }
                }

                // MARK: — Import
                Section("Dados") {
                    Button {
                        showImport = true
                    } label: {
                        Label("Importar agendamentos", systemImage: "square.and.arrow.down")
                    }
                }

                // MARK: — Stats
                Section("Armazenamento local") {
                    InfoRow(label: "Clientes",      value: "\(clients.count)")
                    InfoRow(label: "Serviços",      value: "\(services.count)")
                    InfoRow(label: "Agendamentos",  value: "\(appointments.count)")
                }

                // MARK: — Danger zone
                Section {
                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        Label("Apagar todos os dados", systemImage: "trash")
                    }
                }

                // MARK: — About
                Section("Sobre") {
                    InfoRow(label: "Versão",   value: "1.0")
                    InfoRow(label: "Plataforma", value: "iOS 17+")
                    InfoRow(label: "Dados",    value: "100% local")
                }
            }
            .navigationTitle("Ajustes")
            .sheet(isPresented: $showImport) {
                ImportView()
            }
            .alert("Apagar todos os dados?", isPresented: $showDeleteAlert) {
                Button("Apagar tudo", role: .destructive) { deleteAll() }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Esta ação não pode ser desfeita. Todos os agendamentos, clientes e serviços serão removidos.")
            }
        }
    }

    private func deleteAll() {
        appointments.forEach { ctx.delete($0) }
        clients.forEach      { ctx.delete($0) }
        services.forEach     { ctx.delete($0) }
    }
}

private struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text(value).foregroundColor(.secondary)
        }
    }
}
