import SwiftUI
import SwiftData

struct ServiceFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx
    @Query(sort: \Service.sortOrder) private var services: [Service]

    private let existing: Service?

    @State private var name: String     = ""
    @State private var price: Double    = 0
    @State private var duration: Int    = 60
    @State private var colorHex: String = "#C27BA0"

    private let presetColors = [
        "#C9748A", "#9B59B6", "#E67E22", "#16A085",
        "#2980B9", "#C0392B", "#8B6914", "#27AE60"
    ]

    init(service: Service? = nil) {
        self.existing = service
        _name     = State(initialValue: service?.name ?? "")
        _price    = State(initialValue: service?.defaultPrice ?? 0)
        _duration = State(initialValue: service?.durationMinutes ?? 60)
        _colorHex = State(initialValue: service?.colorHex ?? "#C9748A")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Dados do serviço") {
                    TextField("Nome do serviço", text: $name)

                    HStack {
                        Text("Preço padrão  R$")
                            .foregroundColor(.secondary)
                        TextField("0,00", value: $price, format: .number)
                            .keyboardType(.decimalPad)
                    }

                    Stepper("Duração: \(duration) min", value: $duration, in: 5...480, step: 5)
                }

                Section("Cor") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 12) {
                        ForEach(presetColors, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex) ?? .gray)
                                .frame(width: 34, height: 34)
                                .overlay(
                                    Circle()
                                        .stroke(colorHex == hex ? Color.primary : Color.clear, lineWidth: 2.5)
                                        .padding(3)
                                )
                                .onTapGesture { colorHex = hex }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle(existing == nil ? "Novo Serviço" : "Editar Serviço")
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
        if let svc = existing {
            svc.name             = name.trimmingCharacters(in: .whitespaces)
            svc.defaultPrice     = price
            svc.durationMinutes  = duration
            svc.colorHex         = colorHex
        } else {
            let svc = Service(
                name: name.trimmingCharacters(in: .whitespaces),
                defaultPrice: price,
                durationMinutes: duration,
                colorHex: colorHex,
                sortOrder: services.count
            )
            ctx.insert(svc)
        }
        dismiss()
    }
}
