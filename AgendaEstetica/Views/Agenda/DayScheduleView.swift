import SwiftUI
import SwiftData

struct DayScheduleView: View {
    @Environment(\.modelContext) private var ctx
    let date: Date
    let appointments: [Appointment]
    var onEdit: (Appointment) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Day header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(date.formatted(as: "EEEE").capitalized)
                        .font(.subheadline).foregroundColor(.secondary)
                    Text(date.formatted(as: "d 'de' MMMM"))
                        .font(.title3).fontWeight(.semibold)
                }
                Spacer()
                if !appointments.isEmpty {
                    Text("\(appointments.count) agendamento\(appointments.count == 1 ? "" : "s")")
                        .font(.caption).foregroundColor(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)

            Divider()

            if appointments.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 44))
                        .foregroundColor(Color(hex: "#C27BA0")?.opacity(0.4) ?? .gray)
                    Text("Nenhum agendamento")
                        .font(.subheadline).foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else {
                List {
                    ForEach(appointments) { apt in
                        AppointmentRow(appointment: apt)
                            .contentShape(Rectangle())
                            .onTapGesture { onEdit(apt) }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    deleteAppointment(apt)
                                } label: {
                                    Label("Excluir", systemImage: "trash")
                                }
                                Button {
                                    toggleCompleted(apt)
                                } label: {
                                    Label(
                                        apt.status == .completed ? "Reabrir" : "Concluir",
                                        systemImage: apt.status == .completed
                                            ? "arrow.uturn.left" : "checkmark"
                                    )
                                }
                                .tint(apt.status == .completed ? .orange : .green)
                            }
                    }
                }
                .listStyle(.plain)
            }
        }
    }

    private func deleteAppointment(_ apt: Appointment) {
        NotificationManager.shared.cancel(identifier: apt.notificationIdentifier)
        ctx.delete(apt)
    }

    private func toggleCompleted(_ apt: Appointment) {
        apt.status = apt.status == .completed ? .scheduled : .completed
    }
}

struct AppointmentRow: View {
    let appointment: Appointment

    var body: some View {
        HStack(spacing: 12) {
            // Time + status color bar
            VStack(spacing: 2) {
                Text(appointment.date.formatted(as: "HH:mm"))
                    .font(.caption).fontWeight(.semibold)
                    .foregroundColor(.secondary)
            }
            .frame(width: 44)

            Rectangle()
                .fill(appointment.service?.color ?? Color(hex: "#C27BA0") ?? .purple)
                .frame(width: 3)
                .cornerRadius(2)

            VStack(alignment: .leading, spacing: 3) {
                Text(appointment.client?.name ?? "Sem cliente")
                    .font(.body).fontWeight(.medium)

                HStack(spacing: 6) {
                    if let svc = appointment.service {
                        Text(svc.name)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text(appointment.price.brl)
                        .font(.caption).fontWeight(.semibold)
                        .foregroundColor(Color(hex: "#C27BA0"))
                }

                HStack(spacing: 4) {
                    Image(systemName: appointment.status.systemImage)
                        .font(.caption2)
                    Text(appointment.status.rawValue)
                        .font(.caption2)
                }
                .foregroundColor(appointment.status.color)
            }
        }
        .padding(.vertical, 6)
    }
}
