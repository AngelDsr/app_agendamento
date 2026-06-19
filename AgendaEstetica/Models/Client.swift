import Foundation
import SwiftData

@Model
final class Client {
    var id: UUID
    var name: String
    var phone: String
    var notes: String
    var createdAt: Date

    @Relationship(deleteRule: .cascade)
    var appointments: [Appointment]

    init(name: String, phone: String = "", notes: String = "") {
        self.id = UUID()
        self.name = name
        self.phone = phone
        self.notes = notes
        self.createdAt = Date()
        self.appointments = []
    }
}
