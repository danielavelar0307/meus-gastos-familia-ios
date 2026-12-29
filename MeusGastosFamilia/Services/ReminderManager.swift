import Foundation
import UserNotifications
import UIKit

@MainActor
final class ReminderManager: ObservableObject {
    private enum Keys {
        static let dailyEnabled = "meusgastos.reminder.daily.enabled"
        static let dailyHour = "meusgastos.reminder.daily.hour"
        static let dailyMinute = "meusgastos.reminder.daily.minute"
        static let monthlyEnabled = "meusgastos.reminder.monthly.enabled"
        static let monthlyDay = "meusgastos.reminder.monthly.day"
    }

    private enum NotificationID {
        static let daily = "com.meusgastosmensais.reminder.daily"
        static let monthly = "com.meusgastosmensais.reminder.monthly"
        static let test = "com.meusgastosmensais.reminder.test"
    }

    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @Published var dailyEnabled: Bool
    @Published var dailyTime: Date
    @Published var monthlyEnabled: Bool
    @Published var monthlyDay: Int
    @Published var statusMessage: String?

    init() {
        let defaults = UserDefaults.standard
        let savedHour = defaults.object(forKey: Keys.dailyHour) as? Int ?? 20
        let savedMinute = defaults.object(forKey: Keys.dailyMinute) as? Int ?? 0
        let savedDay = defaults.object(forKey: Keys.monthlyDay) as? Int ?? 28

        self.dailyEnabled = defaults.bool(forKey: Keys.dailyEnabled)
        self.monthlyEnabled = defaults.bool(forKey: Keys.monthlyEnabled)
        self.monthlyDay = min(max(savedDay, 1), 28)

        var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        components.hour = savedHour
        components.minute = savedMinute
        self.dailyTime = Calendar.current.date(from: components) ?? Date()

        Task {
            await refreshAuthorizationStatus()
        }
    }

    func refreshAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    func requestPermissionIfNeeded() async -> Bool {
        await refreshAuthorizationStatus()
        switch authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            do {
                let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
                await refreshAuthorizationStatus()
                return granted
            } catch {
                statusMessage = "Não foi possível solicitar permissão de notificações."
                return false
            }
        case .denied:
            statusMessage = "Ative as notificações em Ajustes do iPhone para receber lembretes."
            return false
        @unknown default:
            return false
        }
    }

    func applyDailyReminder() async {
        let defaults = UserDefaults.standard
        let comps = Calendar.current.dateComponents([.hour, .minute], from: dailyTime)
        let hour = comps.hour ?? 20
        let minute = comps.minute ?? 0

        defaults.set(dailyEnabled, forKey: Keys.dailyEnabled)
        defaults.set(hour, forKey: Keys.dailyHour)
        defaults.set(minute, forKey: Keys.dailyMinute)

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [NotificationID.daily])

        guard dailyEnabled else {
            statusMessage = "Lembrete diário desativado."
            return
        }

        guard await requestPermissionIfNeeded() else {
            dailyEnabled = false
            defaults.set(false, forKey: Keys.dailyEnabled)
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "Hora de registrar os gastos do dia"
        content.body = "Abra o Meus Gastos Família e lance suas despesas em poucos segundos."
        content.sound = .default

        var triggerComponents = DateComponents()
        triggerComponents.hour = hour
        triggerComponents.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: true)
        let request = UNNotificationRequest(identifier: NotificationID.daily, content: content, trigger: trigger)

        do {
            try await center.add(request)
            let formatted = String(format: "%02d:%02d", hour, minute)
            statusMessage = "Lembrete diário agendado para \(formatted)."
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } catch {
            statusMessage = "Não foi possível agendar o lembrete diário."
        }
    }

    func applyMonthlyReminder() async {
        let defaults = UserDefaults.standard
        let safeDay = min(max(monthlyDay, 1), 28)
        monthlyDay = safeDay

        defaults.set(monthlyEnabled, forKey: Keys.monthlyEnabled)
        defaults.set(safeDay, forKey: Keys.monthlyDay)

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [NotificationID.monthly])

        guard monthlyEnabled else {
            statusMessage = "Lembrete de fechamento mensal desativado."
            return
        }

        guard await requestPermissionIfNeeded() else {
            monthlyEnabled = false
            defaults.set(false, forKey: Keys.monthlyEnabled)
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "Revisão mensal da família"
        content.body = "Confira o resumo individual e o total familiar no Meus Gastos antes do fim do mês."
        content.sound = .default

        var triggerComponents = DateComponents()
        triggerComponents.day = safeDay
        triggerComponents.hour = 19
        triggerComponents.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: true)
        let request = UNNotificationRequest(identifier: NotificationID.monthly, content: content, trigger: trigger)

        do {
            try await center.add(request)
            statusMessage = "Lembrete mensal agendado para todo dia \(safeDay) às 19:00."
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } catch {
            statusMessage = "Não foi possível agendar o lembrete mensal."
        }
    }

    func sendTestNotification() async {
        guard await requestPermissionIfNeeded() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Meus Gastos Família"
        content.body = "Seus lembretes nativos do iPhone estão funcionando corretamente."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let request = UNNotificationRequest(identifier: NotificationID.test, content: content, trigger: trigger)

        do {
            try await UNUserNotificationCenter.current().add(request)
            statusMessage = "Notificação de teste enviada (chegará em 5 segundos)."
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } catch {
            statusMessage = "Não foi possível enviar a notificação de teste."
        }
    }

    func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
