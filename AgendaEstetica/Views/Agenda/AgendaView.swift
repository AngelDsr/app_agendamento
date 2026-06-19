import SwiftUI
import SwiftData

struct AgendaView: View {
    @Query(sort: \Appointment.date) private var all: [Appointment]

    @State private var selectedDate = Date()
    @State private var showCalendar = true
    @State private var showNewAppointment = false
    @State private var editingAppointment: Appointment?

    private var dayAppointments: [Appointment] {
        all.filter { $0.date.isSameDay(as: selectedDate) }
            .sorted { $0.date < $1.date }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if showCalendar {
                    CalendarGridView(selectedDate: $selectedDate, appointments: all)
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                    Divider()
                }

                DayScheduleView(
                    date: selectedDate,
                    appointments: dayAppointments,
                    onEdit: { editingAppointment = $0 }
                )
            }
            .navigationTitle("Agenda")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            showCalendar.toggle()
                        }
                    } label: {
                        Image(systemName: showCalendar ? "list.bullet" : "calendar")
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text(selectedDate.formatted(as: "MMMM yyyy").capitalized)
                        .font(.headline)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showNewAppointment = true } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                }
            }
            .sheet(isPresented: $showNewAppointment) {
                AppointmentFormView(initialDate: selectedDate)
            }
            .sheet(item: $editingAppointment) { apt in
                AppointmentFormView(appointment: apt)
            }
        }
    }
}
