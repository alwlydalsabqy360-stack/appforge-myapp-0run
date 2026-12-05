import 'package:permission_handler/permission_handler.dart';

class AppPermissionStatus {
  final PermissionStatus camera;
  final PermissionStatus photos;
  final PermissionStatus notifications;

  const AppPermissionStatus({
    required this.camera,
    required this.photos,
    required this.notifications,
  });

  bool get isCameraGranted => camera.isGranted;
  bool get isPhotosGranted => photos.isGranted || photos.isLimited;
  bool get isNotificationsGranted => notifications.isGranted;
}

class PermissionService {
  static Future<AppPermissionStatus> checkAll() async {
    final cam = await Permission.camera.status;
    final photos = await Permission.photos.status;
    final notif = await Permission.notification.status;
    return AppPermissionStatus(
      camera: cam,
      photos: photos,
      notifications: notif,
    );
  }

  static Future<PermissionStatus> requestCamera() async {
    return Permission.camera.request();
  }

  static Future<PermissionStatus> requestPhotos() async {
    final status = await Permission.photos.request();
    if (status.isDenied) {
      return Permission.storage.request();
    }
    return status;
  }

  static Future<PermissionStatus> requestNotifications() async {
    return Permission.notification.request();
  }

  static Future<bool> openSettings() async {
    return openAppSettings();
  }
}
