import SwiftUI

struct ClientDetailView: View {
    @Bindable var client: Client
    @State private var showEdit = false
    @State private var showNewAppointment = false

    private var sorted: [Appointment] {
        client.appointments.sorted { $0.date > $1.date }
    }

    private var totalSpent: Double {
        client.appointments
            .filter { $0.status == .completed }
            .reduce(0) { $0 + $1.price }
    }

    private var completedCount: Int {
        client.appointments.filter { $0.status == .completed }.count
    }

    var body: some View {
        List {
            // Header card
            Section {
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "#C27BA0")?.opacity(0.15) ?? Color.purple.opacity(0.1))
                            .frame(width: 72, height: 72)
                        Text(client.name.prefix(1).uppercased())
                            .font(.largeTitle).fontWeight(.bold)
                            .foregroundColor(Color(hex: "#C27BA0"))
                    }

                    Text(client.name).font(.title2).fontWeight(.semibold)

                    if !client.phone.isEmpty {
                        Label(client.phone, systemImage: "phone")
                            .font(.subheadline).foregroundColor(.secondary)
                    }
                    if !client.notes.isEmpty {
                        Text(client.notes)
                            .font(.caption).foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }

            // Stats
            Section {
                HStack {
                    StatCard(label: "Visitas", value: "\(completedCount)")
                    Divider()
                    StatCard(label: "Total gasto", value: totalSpent.brl)
                    Divider()
                    StatCard(label: "Pendentes",
                             value: "\(client.appointments.filter { $0.status == .scheduled }.count)")
                }
                .fixedSize(horizontal: false, vertical: true)
            }

            // Appointment history
            Section("Histórico") {
                if sorted.isEmpty {
                    Text("Sem agendamentos").foregroundColor(.secondary)
                } else {
                    ForEach(sorted) { apt in
                        HistoryRow(appointment: apt)
                    }
                }
            }
        }
        .navigationTitle(client.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button("Editar cliente") { showEdit = true }
                    Button("Novo agendamento") { showNewAppointment = true }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            ClientFormView(client: client)
        }
        .sheet(isPresented: $showNewAppointment) {
            AppointmentFormView()
        }
    }
}

private struct StatCard: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.headline).fontWeight(.bold)
            Text(label).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct HistoryRow: View {
    let appointment: Appointment

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(appointment.date.formatted(as: "dd/MM/yyyy HH:mm"))
                    .font(.caption).foregroundColor(.secondary)
                Text(appointment.service?.name ?? "Serviço removido")
                    .font(.body)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(appointment.price.brl)
                    .font(.subheadline).fontWeight(.semibold)
                HStack(spacing: 3) {
                    Image(systemName: appointment.status.systemImage)
                        .font(.caption2)
                    Text(appointment.status.rawValue)
                        .font(.caption2)
                }
                .foregroundColor(appointment.status.color)
            }
        }
        .padding(.vertical, 2)
    }
}
