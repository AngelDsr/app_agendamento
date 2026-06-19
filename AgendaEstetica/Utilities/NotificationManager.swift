import UserNotifications
import Foundation

@MainActor
final class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    @Published var authorized = false

    private init() {
        Task { await checkStatus() }
    }

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            authorized = granted
            return granted
        } catch {
            return false
        }
    }

    private func checkStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        authorized = settings.authorizationStatus == .authorized
    }

    func schedule(for appointment: Appointment) {
        guard appointment.reminderMinutes >= 0 else { return }
        cancel(identifier: appointment.notificationIdentifier)

        let fireDate = appointment.date.addingTimeInterval(
            -Double(appointment.reminderMinutes * 60)
        )
        guard fireDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Lembrete"
        content.body  = [appointment.client?.name,
                         appointment.service?.name]
            .compactMap { $0 }.joined(separator: " — ")
        content.sound = .default

        let comps = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute], from: fireDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(
            identifier: appointment.notificationIdentifier,
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request)
    }

    func cancel(identifier: String) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
