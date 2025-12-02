class NotificationServiceWeb {
  Future<void> cancel(int id) async {
    // No-op on web
  }

  Future<void> initialize() async {
    // No-op on web
  }

  Future<void> schedule(int id, String title, String body, DateTime scheduledDate) async {
    // No-op on web (browser push requires a different implementation)
  }
}

// Provide top-level instance for web.
final notificationService = NotificationServiceWeb();
