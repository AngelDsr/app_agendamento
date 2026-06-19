import SwiftUI
import SwiftData

struct ClientFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx

    private let existing: Client?
    var onSave: ((Client) -> Void)?

    @State private var name  = ""
    @State private var phone = ""
    @State private var notes = ""

    init(client: Client? = nil, onSave: ((Client) -> Void)? = nil) {
        self.existing = client
        self.onSave   = onSave
        _name  = State(initialValue: client?.name  ?? "")
        _phone = State(initialValue: client?.phone ?? "")
        _notes = State(initialValue: client?.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Dados do cliente") {
                    TextField("Nome completo", text: $name)
                    TextField("Telefone / WhatsApp", text: $phone)
                        .keyboardType(.phonePad)
                }
                Section("Observações") {
                    TextField("Alergias, preferências…", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(existing == nil ? "Novo Cliente" : "Editar Cliente")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") { save() }
                        .fontWeight(.semibold)
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        if let client = existing {
            client.name  = name.trimmingCharacters(in: .whitespaces)
            client.phone = phone.trimmingCharacters(in: .whitespaces)
            client.notes = notes.trimmingCharacters(in: .whitespaces)
            onSave?(client)
        } else {
            let client = Client(
                name:  name.trimmingCharacters(in: .whitespaces),
                phone: phone.trimmingCharacters(in: .whitespaces),
                notes: notes.trimmingCharacters(in: .whitespaces)
            )
            ctx.insert(client)
            onSave?(client)
        }
        dismiss()
    }
}
