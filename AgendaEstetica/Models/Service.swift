import Foundation
import SwiftData
import SwiftUI

@Model
final class Service {
    var id: UUID
    var name: String
    var defaultPrice: Double
    var durationMinutes: Int
    var colorHex: String
    var sortOrder: Int

    @Relationship(deleteRule: .nullify)
    var appointments: [Appointment]

    var color: Color {
        Color(hex: colorHex) ?? .purple
    }

    init(name: String, defaultPrice: Double, durationMinutes: Int = 60,
         colorHex: String = "#C9748A", sortOrder: Int = 0) {
        self.id = UUID()
        self.name = name
        self.defaultPrice = defaultPrice
        self.durationMinutes = durationMinutes
        self.colorHex = colorHex
        self.sortOrder = sortOrder
        self.appointments = []
    }
}
