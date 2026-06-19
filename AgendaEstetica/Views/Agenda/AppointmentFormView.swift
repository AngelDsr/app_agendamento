import SwiftUI
import SwiftData

struct AppointmentFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx
    @Query(sort: \Client.name) private var clients: [Client]
    @Query(sort: \Service.sortOrder) private var services: [Service]

    // Editing existing vs creating new
    private let existing: Appointment?

    @State private var selectedClient: Client?
    @State private var selectedService: Service?
    @State private var date: Date
    @State private var price: Double = 0
    @State private var notes: String = ""
    @State private var status: AppointmentStatus = .scheduled
    @State private var reminderMinutes: Int = -1
    @State private var showClientPicker = false
    @State private var showServicePicker = false
    @State private var showNewClient = false

    @AppStorage("notificationsEnabled") private var notificationsEnabled = false
    @AppStorage("defaultReminderMinutes") private var defaultReminderMinutes = 60

    init(initialDate: Date = Date()) {
        self.existing = nil
        _date = State(initialValue: initialDate)
    }

    init(appointment: Appointment) {
        self.existing = appointment
        _date             = State(initialValue: appointment.date)
        _price            = State(initialValue: appointment.price)
        _notes            = State(initialValue: appointment.notes)
        _status           = State(initialValue: appointment.status)
        _reminderMinutes  = State(initialValue: appointment.reminderMinutes)
        _selectedClient   = State(initialValue: appointment.client)
        _selectedService  = State(initialValue: appointment.service)
    }

    var body: some View {
        NavigationStack {
            Form {
                // MARK: — Client
                Section("Cliente") {
                    if let client = selectedClient {
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .foregroundColor(Color(hex: "#C27BA0"))
                            Text(client.name)
                            Spacer()
                            Button("Alterar") { showClientPicker = true }
                                .font(.caption).foregroundColor(.secondary)
                        }
                    } else {
                        Button {
                            showClientPicker = true
                        } label: {
                            HStack {
                                Image(systemName: "person.badge.plus")
                                Text("Selecionar cliente")
                            }
                        }
                    }
                }

                // MARK: — Service
                Section("Serviço") {
                    if let svc = selectedService {
                        HStack {
                            Circle()
                                .fill(svc.color)
                                .frame(width: 10, height: 10)
                            Text(svc.name)
                            Spacer()
                            Button("Alterar") { showServicePicker = true }
                                .font(.caption).foregroundColor(.secondary)
                        }
                    } else {
                        Button {
                            showServicePicker = true
                        } label: {
                            HStack {
                                Image(systemName: "sparkles")
                                Text("Selecionar serviço")
                            }
                        }
                    }
                }

                // MARK: — Date & Time
                Section("Data e horário") {
                    DatePicker("Data", selection: $date, displayedComponents: [.date])
                    DatePicker("Horário", selection: $date, displayedComponents: [.hourAndMinute])
                }

                // MARK: — Price
                Section("Valor") {
                    HStack {
                        Text("R$")
                            .foregroundColor(.secondary)
                        TextField("0,00", value: $price, format: .number)
                            .keyboardType(.decimalPad)
                    }
                }

                // MARK: — Status (edit only)
                if existing != nil {
                    Section("Status") {
                        Picker("Status", selection: $status) {
                            ForEach(AppointmentStatus.allCases, id: \.self) { s in
                                Label(s.rawValue, systemImage: s.systemImage).tag(s)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }

                // MARK: — Reminder
                if notificationsEnabled {
                    Section("Lembrete") {
                        Picker("Lembrar com antecedência", selection: $reminderMinutes) {
                            Text("Sem lembrete").tag(-1)
                            Text("15 minutos").tag(15)
                            Text("30 minutos").tag(30)
                            Text("1 hora").tag(60)
                            Text("2 horas").tag(120)
                            Text("1 dia").tag(1440)
                        }
                        .pickerStyle(.menu)
                    }
                }

                // MARK: — Notes
                Section("Observações") {
                    TextField("Observações opcionais", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(existing == nil ? "Novo Agendamento" : "Editar Agendamento")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") { save() }
                        .fontWeight(.semibold)
                        .disabled(selectedClient == nil || selectedService == nil)
                }
            }
            .sheet(isPresented: $showClientPicker) {
                ClientPickerView(selected: $selectedClient, showNewClient: $showNewClient)
            }
            .sheet(isPresented: $showNewClient) {
                ClientFormView { newClient in
                    selectedClient = newClient
                }
            }
            .sheet(isPresented: $showServicePicker) {
                ServicePickerView(selected: $selectedService) { svc in
                    if price == 0 || price == (existing?.service?.defaultPrice ?? 0) {
                        price = svc.defaultPrice
                    }
                }
            }
            .onAppear {
                if existing == nil && notificationsEnabled {
                    reminderMinutes = defaultReminderMinutes
                }
            }
        }
    }

    private func save() {
        let apt = existing ?? Appointment(date: date)
        apt.date    = date
        apt.price   = price
        apt.notes   = notes
        apt.status  = status
        apt.reminderMinutes = reminderMinutes
        apt.client  = selectedClient
        apt.service = selectedService

        if existing == nil { ctx.insert(apt) }

        NotificationManager.shared.cancel(identifier: apt.notificationIdentifier)
        if notificationsEnabled { NotificationManager.shared.schedule(for: apt) }

        dismiss()
    }
}

// MARK: — Client Picker Sheet
struct ClientPickerView: View {
    @Binding var selected: Client?
    @Binding var showNewClient: Bool
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Client.name) private var clients: [Client]
    @State private var search = ""

    var filtered: [Client] {
        search.isEmpty ? clients : clients.filter {
            $0.name.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Button {
                    dismiss()
                    showNewClient = true
                } label: {
                    Label("Novo cliente…", systemImage: "plus.circle")
                }

                ForEach(filtered) { client in
                    HStack {
                        Text(client.name)
                        Spacer()
                        if selected?.id == client.id {
                            Image(systemName: "checkmark").foregroundColor(Color(hex: "#C27BA0"))
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selected = client
                        dismiss()
                    }
                }
            }
            .searchable(text: $search, prompt: "Buscar cliente")
            .navigationTitle("Clientes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }
}

// MARK: — Service Picker Sheet
struct ServicePickerView: View {
    @Binding var selected: Service?
    var onSelect: (Service) -> Void
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Service.sortOrder) private var services: [Service]

    var body: some View {
        NavigationStack {
            List(services) { svc in
                HStack {
                    Circle()
                        .fill(svc.color)
                        .frame(width: 12, height: 12)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(svc.name)
                        Text(svc.defaultPrice.brl)
                            .font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                    if selected?.id == svc.id {
                        Image(systemName: "checkmark").foregroundColor(Color(hex: "#C27BA0"))
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selected = svc
                    onSelect(svc)
                    dismiss()
                }
            }
            .navigationTitle("Serviços")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }
}
