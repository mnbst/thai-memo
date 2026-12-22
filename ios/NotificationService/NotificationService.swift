import UserNotifications

/// 毎日例文の通知にスースーの絵を付ける。
///
/// サーバー（deliverDailySentence）は APNs の mutable-content を立て、
/// FCM の fcm_options.image に絵の URL を載せて送る。ここでその絵を取ってきて
/// 通知に添える。取れなければ文字だけの通知をそのまま出す。
class NotificationService: UNNotificationServiceExtension {
    private var contentHandler: ((UNNotificationContent) -> Void)?
    private var bestAttempt: UNMutableNotificationContent?

    override func didReceive(
        _ request: UNNotificationRequest,
        withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void
    ) {
        self.contentHandler = contentHandler
        let content = request.content.mutableCopy() as? UNMutableNotificationContent
        bestAttempt = content
        guard let content,
              let options = content.userInfo["fcm_options"] as? [String: Any],
              let image = options["image"] as? String,
              let url = URL(string: image)
        else {
            finish(request.content)
            return
        }
        URLSession.shared.downloadTask(with: url) { [weak self] location, _, _ in
            if let location {
                let ext = url.pathExtension.isEmpty ? "png" : url.pathExtension
                let file = URL(fileURLWithPath: NSTemporaryDirectory())
                    .appendingPathComponent(UUID().uuidString)
                    .appendingPathExtension(ext)
                if (try? FileManager.default.moveItem(at: location, to: file)) != nil,
                   let attachment = try? UNNotificationAttachment(identifier: "mascot", url: file)
                {
                    content.attachments = [attachment]
                }
            }
            self?.finish(content)
        }.resume()
    }

    /// 時間切れ（約30秒）になったら、絵なしで出す。
    override func serviceExtensionTimeWillExpire() {
        if let bestAttempt { finish(bestAttempt) }
    }

    private func finish(_ content: UNNotificationContent) {
        guard let handler = contentHandler else { return }
        contentHandler = nil
        handler(content)
    }
}
