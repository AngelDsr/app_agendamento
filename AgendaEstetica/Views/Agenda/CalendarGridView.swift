import SwiftUI

private let cal = Calendar.current
private let weekdaySymbols = ["Dom","Seg","Ter","Qua","Qui","Sex","Sáb"]

struct CalendarGridView: View {
    @Binding var selectedDate: Date
    let appointments: [Appointment]

    @State private var displayMonth: Date

    init(selectedDate: Binding<Date>, appointments: [Appointment]) {
        _selectedDate = selectedDate
        self.appointments = appointments
        _displayMonth = State(initialValue: selectedDate.wrappedValue.startOfMonth)
    }

    private var daysInGrid: [Date?] {
        guard let range = cal.range(of: .day, in: .month, for: displayMonth) else { return [] }
        let firstWeekday = cal.component(.weekday, from: displayMonth) - 1 // 0-indexed
        let leading = Array(repeating: Date?.none, count: firstWeekday)
        let days: [Date?] = range.compactMap { day -> Date? in
            cal.date(byAdding: .day, value: day - 1, to: displayMonth)
        }
        return leading + days
    }

    private func appointmentCount(on date: Date) -> Int {
        appointments.filter { $0.date.isSameDay(as: date) && $0.status != .cancelled }.count
    }

    var body: some View {
        VStack(spacing: 6) {
            // Month navigation
            HStack {
                Button { changeMonth(-1) } label: {
                    Image(systemName: "chevron.left").padding(6)
                }
                Spacer()
                Text(displayMonth.formatted(as: "MMMM yyyy").capitalized)
                    .font(.subheadline).fontWeight(.semibold)
                Spacer()
                Button { changeMonth(1) } label: {
                    Image(systemName: "chevron.right").padding(6)
                }
            }
            .foregroundColor(.primary)

            // Weekday headers
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 4) {
                ForEach(weekdaySymbols, id: \.self) { sym in
                    Text(sym)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }

                ForEach(Array(daysInGrid.enumerated()), id: \.offset) { _, date in
                    if let date {
                        DayCell(
                            date: date,
                            isSelected: date.isSameDay(as: selectedDate),
                            isToday: date.isSameDay(as: Date()),
                            dotCount: min(appointmentCount(on: date), 3)
                        )
                        .onTapGesture {
                            selectedDate = date
                            // Sync display month if tapping different month day
                            displayMonth = date.startOfMonth
                        }
                    } else {
                        Color.clear.frame(height: 40)
                    }
                }
            }
        }
        .onChange(of: selectedDate) { _, new in
            if !new.startOfMonth.isSameDay(as: displayMonth) {
                displayMonth = new.startOfMonth
            }
        }
    }

    private func changeMonth(_ offset: Int) {
        guard let next = cal.date(byAdding: .month, value: offset, to: displayMonth) else { return }
        withAnimation(.easeInOut(duration: 0.2)) { displayMonth = next }
    }
}

private struct DayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let dotCount: Int

    var body: some View {
        VStack(spacing: 2) {
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.callout)
                .fontWeight(isToday ? .bold : .regular)
                .foregroundColor(
                    isSelected ? .white
                    : isToday  ? Color(hex: "#C27BA0") ?? .purple
                    : .primary
                )
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(isSelected ? (Color(hex: "#C27BA0") ?? .purple) : Color.clear)
                )

            HStack(spacing: 2) {
                ForEach(0..<dotCount, id: \.self) { _ in
                    Circle()
                        .fill(isSelected ? Color.white.opacity(0.8) : (Color(hex: "#C27BA0") ?? .purple))
                        .frame(width: 4, height: 4)
                }
            }
            .frame(height: 4)
        }
        .frame(height: 46)
    }
}
