import 'package:permission_handler/permission_handler.dart';

abstract class PermissionService {
  Future<bool> requestMicrophonePermission();
}

class PermissionServiceImpl implements PermissionService {
  @override
  Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }
}
