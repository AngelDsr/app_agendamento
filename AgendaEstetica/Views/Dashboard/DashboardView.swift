import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {
    @Query(sort: \Appointment.date) private var appointments: [Appointment]

    enum Period: String, CaseIterable {
        case day   = "Hoje"
        case week  = "Semana"
        case month = "Mês"
        case all   = "Total"
    }

    @State private var period: Period = .month

    private var filtered: [Appointment] {
        let now = Date()
        switch period {
        case .day:   return appointments.filter { $0.date.isSameDay(as: now) }
        case .week:  return appointments.filter { $0.date >= now.startOfWeek && $0.date <= now.endOfWeek }
        case .month: return appointments.filter { $0.date >= now.startOfMonth && $0.date <= now.endOfMonth }
        case .all:   return appointments
        }
    }

    private var completed: [Appointment] {
        filtered.filter { $0.status == .completed }
    }

    private var totalRevenue: Double { completed.reduce(0) { $0 + $1.price } }
    private var totalCount: Int { filtered.count }
    private var completedCount: Int { completed.count }

    // Revenue per service
    private var revenueByService: [(name: String, total: Double, color: Color)] {
        var dict: [String: (Double, Color)] = [:]
        for apt in completed {
            let name = apt.service?.name ?? "Outros"
            let color = apt.service?.color ?? Color(hex: "#C27BA0") ?? .purple
            let current = dict[name] ?? (0, color)
            dict[name] = (current.0 + apt.price, current.1)
        }
        return dict.map { ($0.key, $0.value.0, $0.value.1) }
            .sorted { $0.total > $1.total }
    }

    // Revenue by day for chart (last 30 or within period)
    private var revenueByDay: [(day: Date, total: Double)] {
        var dict: [Date: Double] = [:]
        for apt in completed {
            let key = apt.date.startOfDay
            dict[key, default: 0] += apt.price
        }
        return dict.map { ($0.key, $0.value) }.sorted { $0.day < $1.day }
    }

    // Top clients
    private var topClients: [(name: String, count: Int, total: Double)] {
        var dict: [String: (Int, Double)] = [:]
        for apt in completed {
            let name = apt.client?.name ?? "Sem cliente"
            let c = dict[name] ?? (0, 0)
            dict[name] = (c.0 + 1, c.1 + apt.price)
        }
        return dict.map { ($0.key, $0.value.0, $0.value.1) }
            .sorted { $0.total > $1.total }
            .prefix(5)
            .map { $0 }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Period selector
                    Picker("Período", selection: $period) {
                        ForEach(Period.allCases, id: \.self) { p in
                            Text(p.rawValue).tag(p)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    // KPI cards
                    HStack(spacing: 12) {
                        KPICard(label: "Agendamentos", value: "\(totalCount)", icon: "calendar", color: .blue)
                        KPICard(label: "Concluídos", value: "\(completedCount)", icon: "checkmark.circle.fill", color: Color(hex: "#27AE60") ?? .green)
                    }
                    .padding(.horizontal)

                    HStack(spacing: 12) {
                        KPICard(label: "Faturamento", value: totalRevenue.brl, icon: "brazilianrealsign.circle.fill", color: Color(hex: "#C27BA0") ?? .purple)
                        KPICard(label: "Ticket médio",
                                value: completedCount > 0 ? (totalRevenue / Double(completedCount)).brl : "—",
                                icon: "chart.line.uptrend.xyaxis", color: .orange)
                    }
                    .padding(.horizontal)

                    // Revenue over time chart
                    if revenueByDay.count > 1 {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Faturamento por dia")
                                .font(.headline)
                                .padding(.horizontal)

                            Chart(revenueByDay, id: \.day) { item in
                                BarMark(
                                    x: .value("Dia", item.day, unit: .day),
                                    y: .value("R$", item.total)
                                )
                                .foregroundStyle(Color(hex: "#C27BA0") ?? .purple)
                                .cornerRadius(4)
                            }
                            .chartXAxis {
                                AxisMarks(values: .stride(by: .day, count: max(1, revenueByDay.count / 6))) {
                                    AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                                }
                            }
                            .frame(height: 160)
                            .padding(.horizontal)
                        }
                        .padding(.vertical, 8)
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
                        .padding(.horizontal)
                    }

                    // Revenue by service chart
                    if !revenueByService.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Por serviço")
                                .font(.headline)
                                .padding(.horizontal)

                            Chart(revenueByService, id: \.name) { item in
                                SectorMark(
                                    angle: .value("Valor", item.total),
                                    innerRadius: .ratio(0.55),
                                    angularInset: 2
                                )
                                .foregroundStyle(item.color)
                                .cornerRadius(4)
                            }
                            .frame(height: 180)
                            .padding(.horizontal)

                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(revenueByService, id: \.name) { item in
                                    HStack(spacing: 8) {
                                        Circle().fill(item.color).frame(width: 10, height: 10)
                                        Text(item.name).font(.caption)
                                        Spacer()
                                        Text(item.total.brl).font(.caption).fontWeight(.semibold)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        .padding(.vertical, 12)
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
                        .padding(.horizontal)
                    }

                    // Top clients
                    if !topClients.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Top clientes")
                                .font(.headline)

                            ForEach(Array(topClients.enumerated()), id: \.offset) { i, item in
                                HStack(spacing: 12) {
                                    Text("\(i + 1)")
                                        .font(.caption).fontWeight(.bold)
                                        .foregroundColor(.secondary)
                                        .frame(width: 18)
                                    Text(item.name).font(.body)
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 1) {
                                        Text(item.total.brl)
                                            .font(.subheadline).fontWeight(.semibold)
                                        Text("\(item.count) visita\(item.count == 1 ? "" : "s")")
                                            .font(.caption2).foregroundColor(.secondary)
                                    }
                                }
                                if i < topClients.count - 1 { Divider() }
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
                        .padding(.horizontal)
                    }

                    if completed.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "chart.bar")
                                .font(.system(size: 44))
                                .foregroundColor(Color(hex: "#C27BA0")?.opacity(0.3) ?? .gray)
                            Text("Sem dados para o período")
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(40)
                    }
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Resumo")
        }
    }
}

private struct KPICard: View {
    let label: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title3)
                Spacer()
            }
            Text(value)
                .font(.title2).fontWeight(.bold)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.caption).foregroundColor(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}
