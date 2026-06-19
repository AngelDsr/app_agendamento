import SwiftUI
import SwiftData

struct ServicesListView: View {
    @Environment(\.modelContext) private var ctx
    @Query(sort: \Service.sortOrder) private var services: [Service]
    @State private var showForm = false
    @State private var editing: Service?

    var body: some View {
        NavigationStack {
            Group {
                if services.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 52))
                            .foregroundColor(Color(hex: "#C27BA0")?.opacity(0.4) ?? .gray)
                        Text("Nenhum serviço cadastrado")
                            .foregroundColor(.secondary)
                        Button("Adicionar serviço") { showForm = true }
                            .buttonStyle(.borderedProminent)
                            .tint(Color(hex: "#C27BA0"))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(services) { svc in
                            ServiceRow(service: svc)
                                .contentShape(Rectangle())
                                .onTapGesture { editing = svc }
                        }
                        .onDelete(perform: delete)
                        .onMove(perform: move)
                    }
                }
            }
            .navigationTitle("Serviços")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showForm = true } label: {
                        Image(systemName: "plus")
                    }
                }
                if !services.isEmpty {
                    ToolbarItem(placement: .navigationBarLeading) {
                        EditButton()
                    }
                }
            }
            .sheet(isPresented: $showForm) {
                ServiceFormView()
            }
            .sheet(item: $editing) { svc in
                ServiceFormView(service: svc)
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for i in offsets { ctx.delete(services[i]) }
    }

    private func move(from source: IndexSet, to destination: Int) {
        var reordered = services
        reordered.move(fromOffsets: source, toOffset: destination)
        for (i, svc) in reordered.enumerated() { svc.sortOrder = i }
    }
}

struct ServiceRow: View {
    let service: Service

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 8)
                .fill(service.color)
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: "sparkles")
                        .foregroundColor(.white)
                        .font(.system(size: 18))
                }

            VStack(alignment: .leading, spacing: 3) {
                Text(service.name).font(.body)
                HStack(spacing: 8) {
                    Text(service.defaultPrice.brl)
                        .font(.subheadline).fontWeight(.semibold)
                        .foregroundColor(Color(hex: "#C27BA0"))
                    Text("·")
                    Text("\(service.durationMinutes) min")
                        .font(.caption).foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
