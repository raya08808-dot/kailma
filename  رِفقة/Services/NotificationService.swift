import Foundation
import UserNotifications

/// Daily local reminder per routine. Local notifications only, no server and no data leaves the device.
enum NotificationService {
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound])) ?? false
    }

    static func schedule(_ setting: RoutineSetting) async {
        let center = UNUserNotificationCenter.current()
        let id = "kalima.\(setting.routineRaw)"
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard setting.isEnabled, setting.remindersOn else { return }

        let content = UNMutableNotificationContent()
        content.title = "رِفقة: نشاط اليوم جاهز"
        content.body = setting.routine.title
        content.sound = .default

        var comps = DateComponents()
        comps.hour = setting.reminderHour
        comps.minute = setting.reminderMinute
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
