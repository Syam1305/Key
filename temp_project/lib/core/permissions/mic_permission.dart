import 'package:permission_handler/permission_handler.dart';

/// The IME service cannot show a permission dialog (no Activity/window to
/// show it from — see `VoiceRecognitionChannel.kt`'s doc comment). The
/// companion app requests RECORD_AUDIO here; once granted, it's granted
/// system-wide for the app's UID, so the keyboard service can use the mic
/// without asking again.
class MicPermission {
  MicPermission._();

  static Future<bool> isGranted() async {
    return Permission.microphone.status.then((s) => s.isGranted);
  }

  static Future<bool> request() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }
}
