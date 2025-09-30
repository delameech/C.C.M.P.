import Foundation
import UserNotifications

protocol NotificationService {
    func requestPermission() async throws -> Bool
    func scheduleNotification(title: String, body: String, date: Date) async throws
    func registerForPushNotifications(deviceToken: Data) async throws
}

final class AppleNotificationService: NotificationService {
    private let center = UNUserNotificationCenter.current()
    
    func requestPermission() async throws -> Bool {
        let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        return granted
    }
    
    func scheduleNotification(title: String, body: String, date: Date) async throws {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )
        
        try await center.add(request)
    }
    
    func registerForPushNotifications(deviceToken: Data) async throws {
        // TODO: Send device token to backend
        // try await supabase
        //     .from("device_tokens")
        //     .insert(["user_id": userId, "token": deviceToken.hexString])
        //     .execute()
    }
}
