// Conditional export: web gets a no-op implementation, other platforms get the IO implementation.
export 'notification_service_io.dart' if (dart.library.html) 'notification_service_web.dart';

