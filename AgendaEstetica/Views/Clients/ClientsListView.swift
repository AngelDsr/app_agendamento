import SwiftUI
import SwiftData

struct ClientsListView: View {
    @Environment(\.modelContext) private var ctx
    @Query(sort: \Client.name) private var clients: [Client]
    @State private var search = ""
    @State private var showForm = false

    var filtered: [Client] {
        search.isEmpty ? clients : clients.filter {
            $0.name.localizedCaseInsensitiveContains(search) ||
            $0.phone.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if clients.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "person.2")
                            .font(.system(size: 52))
                            .foregroundColor(Color(hex: "#C27BA0")?.opacity(0.4) ?? .gray)
                        Text("Nenhum cliente cadastrado")
                            .foregroundColor(.secondary)
                        Button("Adicionar cliente") { showForm = true }
                            .buttonStyle(.borderedProminent)
                            .tint(Color(hex: "#C27BA0"))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(filtered) { client in
                            NavigationLink { ClientDetailView(client: client) } label: {
                                ClientRow(client: client)
                            }
                        }
                        .onDelete(perform: delete)
                    }
                    .searchable(text: $search, prompt: "Nome ou telefone")
                }
            }
            .navigationTitle("Clientes")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showForm = true } label: {
                        Image(systemName: "plus")
                    }
                }
                if !clients.isEmpty {
                    ToolbarItem(placement: .navigationBarLeading) {
                        EditButton()
                    }
                }
            }
            .sheet(isPresented: $showForm) {
                ClientFormView()
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for i in offsets { ctx.delete(filtered[i]) }
    }
}

struct ClientRow: View {
    let client: Client

    private var completedCount: Int {
        client.appointments.filter { $0.status == .completed }.count
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: "#C27BA0")?.opacity(0.15) ?? Color.purple.opacity(0.15))
                    .frame(width: 42, height: 42)
                Text(client.name.prefix(1).uppercased())
                    .font(.title3).fontWeight(.semibold)
                    .foregroundColor(Color(hex: "#C27BA0"))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(client.name).font(.body)
                if !client.phone.isEmpty {
                    Text(client.phone)
                        .font(.caption).foregroundColor(.secondary)
                }
            }

            Spacer()

            if completedCount > 0 {
                Text("\(completedCount)×")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
