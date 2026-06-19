import Foundation
import SwiftData
import SwiftUI

enum AppointmentStatus: String, Codable, CaseIterable {
    case scheduled  = "Agendado"
    case completed  = "Concluído"
    case cancelled  = "Cancelado"
    case noShow     = "Não compareceu"

    var color: Color {
        switch self {
        case .scheduled:  return .blue
        case .completed:  return Color(hex: "#27AE60") ?? .green
        case .cancelled:  return .red
        case .noShow:     return .orange
        }
    }

    var systemImage: String {
        switch self {
        case .scheduled:  return "clock.fill"
        case .completed:  return "checkmark.circle.fill"
        case .cancelled:  return "xmark.circle.fill"
        case .noShow:     return "person.crop.circle.badge.xmark"
        }
    }
}

@Model
final class Appointment {
    var id: UUID
    var date: Date
    var price: Double
    var notes: String
    var status: AppointmentStatus
    var reminderMinutes: Int        // -1 = sem lembrete
    var notificationIdentifier: String

    var client: Client?
    var service: Service?

    init(date: Date, price: Double = 0, notes: String = "",
         status: AppointmentStatus = .scheduled, reminderMinutes: Int = -1) {
        self.id = UUID()
        self.date = date
        self.price = price
        self.notes = notes
        self.status = status
        self.reminderMinutes = reminderMinutes
        self.notificationIdentifier = UUID().uuidString
    }
}
