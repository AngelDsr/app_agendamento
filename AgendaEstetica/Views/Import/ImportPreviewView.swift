import SwiftUI
import SwiftData

struct ImportPreviewView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx
    @Query(sort: \Client.name)  private var existingClients:  [Client]
    @Query(sort: \Service.name) private var existingServices: [Service]

    @State var rows: [ParsedRow]
    let delimiter: String
    let dateFormat: String

    @State private var importing = false
    @State private var importDone = false
    @State private var importedCount = 0

    private var validCount: Int   { rows.filter { $0.isValid }.count }
    private var invalidCount: Int { rows.filter { !$0.isValid }.count }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Summary bar
                HStack(spacing: 0) {
                    SummaryBadge(count: validCount,   label: "válidas",  color: Color(hex: "#27AE60") ?? .green)
                    Divider().frame(height: 40)
                    SummaryBadge(count: invalidCount, label: "com erro", color: .red)
                    Divider().frame(height: 40)
                    SummaryBadge(count: rows.count,   label: "total",    color: .secondary)
                }
                .padding(.vertical, 8)
                .background(Color(.systemGroupedBackground))

                Divider()

                List {
                    ForEach($rows) { $row in
                        RowCard(row: $row)
                    }
                }
                .listStyle(.plain)

                Divider()

                // Import button
                if !importDone {
                    Button {
                        performImport()
                    } label: {
                        if importing {
                            ProgressView().tint(.white)
                        } else {
                            Text("Importar \(validCount) agendamento\(validCount == 1 ? "" : "s")")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(validCount > 0 ? (Color(hex: "#C27BA0") ?? .purple) : Color.gray)
                    .foregroundColor(.white)
                    .disabled(validCount == 0 || importing)
                } else {
                    VStack(spacing: 6) {
                        Label("Importação concluída — \(importedCount) agendamento\(importedCount == 1 ? "" : "s")",
                              systemImage: "checkmark.circle.fill")
                            .foregroundColor(Color(hex: "#27AE60") ?? .green)
                            .font(.subheadline).fontWeight(.semibold)
                        Button("Fechar") { dismiss() }
                    }
                    .padding()
                }
            }
            .navigationTitle("Pré-visualização")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar") { dismiss() }
                }
            }
        }
    }

    private func performImport() {
        importing = true
        var count = 0

        for row in rows where row.isValid {
            guard let date = row.date else { continue }

            // Find or create client
            let client: Client
            if let existing = existingClients.first(where: {
                $0.name.localizedCaseInsensitiveCompare(row.clientName) == .orderedSame
            }) {
                client = existing
            } else {
                let new = Client(name: row.clientName)
                ctx.insert(new)
                client = new
            }

            // Find service (loose match)
            let service = existingServices.first {
                $0.name.localizedCaseInsensitiveContains(row.serviceName) ||
                row.serviceName.localizedCaseInsensitiveContains($0.name)
            }

            let apt = Appointment(
                date:  date,
                price: row.price ?? service?.defaultPrice ?? 0,
                notes: row.notes,
                status: .completed
            )
            apt.client  = client
            apt.service = service
            ctx.insert(apt)
            count += 1
        }

        importing = false
        importedCount = count
        importDone = true
    }
}

private struct SummaryBadge: View {
    let count: Int
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text("\(count)").font(.title3).fontWeight(.bold).foregroundColor(color)
            Text(label).font(.caption2).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct RowCard: View {
    @Binding var row: ParsedRow

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: row.isValid ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .foregroundColor(row.isValid ? (Color(hex: "#27AE60") ?? .green) : .red)
                Text("Linha \(row.lineNumber)")
                    .font(.caption).foregroundColor(.secondary)
                Spacer()
                if let price = row.price {
                    Text(price.brl).font(.caption).fontWeight(.semibold)
                }
            }

            if let error = row.parseError {
                Text(error)
                    .font(.caption2)
                    .foregroundColor(.red)
                    .padding(4)
                    .background(Color.red.opacity(0.08))
                    .cornerRadius(4)
            }

            if row.isValid {
                HStack(spacing: 8) {
                    Label(row.clientName, systemImage: "person")
                    Text("·")
                    Label(row.serviceName, systemImage: "sparkles")
                }
                .font(.caption)

                if let date = row.date {
                    Label(date.formatted(as: "dd/MM/yyyy HH:mm"), systemImage: "clock")
                        .font(.caption).foregroundColor(.secondary)
                }
            } else {
                Text(row.rawLine)
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            // Allow manual override of client/service name
            if !row.isValid && row.date != nil {
                VStack(spacing: 4) {
                    TextField("Corrigir nome do cliente", text: $row.clientName)
                        .textFieldStyle(.roundedBorder).font(.caption)
                    TextField("Corrigir serviço", text: $row.serviceName)
                        .textFieldStyle(.roundedBorder).font(.caption)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
