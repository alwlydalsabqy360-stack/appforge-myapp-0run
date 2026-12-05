import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/permission_service.dart';
import '../theme/app_theme.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with WidgetsBindingObserver {
  AppPermissionStatus? _status;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
    }
  }

  Future<void> _refresh() async {
    final s = await PermissionService.checkAll();
    if (mounted) {
      setState(() {
        _status = s;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('صلاحيات النظام والخصوصية')),
      body: _loading || _status == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.deepEmerald, AppColors.primaryGreen],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.verified_user_rounded,
                          color: Colors.white, size: 36),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'التحكم الكامل بالصلاحيات',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'تُستخدم الصلاحيات فقط لتصوير وجباتك وحفظ سجلاتك الغذائية على جهازك بأمان.',
                              style: TextStyle(
                                color: Color(0xFFE1F2E8),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _PermissionTile(
                  icon: Icons.camera_alt_rounded,
                  title: 'الوصول إلى الكاميرا',
                  subtitle: 'لتصوير الوجبات مباشرة وتحليل السعرات والدهون.',
                  status: _status!.camera,
                  onRequest: () async {
                    final res = await PermissionService.requestCamera();
                    if (res.isPermanentlyDenied) {
                      await PermissionService.openSettings();
                    }
                    await _refresh();
                  },
                ),
                const SizedBox(height: 12),
                _PermissionTile(
                  icon: Icons.photo_library_rounded,
                  title: 'الوصول إلى الصور والمعرض',
                  subtitle: 'لاختيار صور وجبات محفوظة مسبقاً على جهازك.',
                  status: _status!.photos,
                  onRequest: () async {
                    final res = await PermissionService.requestPhotos();
                    if (res.isPermanentlyDenied) {
                      await PermissionService.openSettings();
                    }
                    await _refresh();
                  },
                ),
                const SizedBox(height: 12),
                _PermissionTile(
                  icon: Icons.notifications_active_rounded,
                  title: 'الإشعارات والتنبيهات',
                  subtitle: 'لتذكيرك بتسجيل الوجبات وشرب الماء يومياً.',
                  status: _status!.notifications,
                  onRequest: () async {
                    final res = await PermissionService.requestNotifications();
                    if (res.isPermanentlyDenied) {
                      await PermissionService.openSettings();
                    }
                    await _refresh();
                  },
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: PermissionService.openSettings,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryGreen,
                    side: const BorderSide(color: AppColors.primaryGreen),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.settings_outlined),
                  label: const Text('فتح إعدادات التطبيق في أندرويد'),
                ),
              ],
            ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final PermissionStatus status;
  final VoidCallback onRequest;

  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.onRequest,
  });

  @override
  Widget build(BuildContext context) {
    final granted = status.isGranted || status.isLimited;
    final permDenied = status.isPermanentlyDenied;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: granted ? AppColors.mintChip : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: granted ? AppColors.primaryGreen : AppColors.fatAmber,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: granted
                              ? AppColors.mintChip
                              : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          granted
                              ? 'مفعّلة'
                              : permDenied
                                  ? 'مرفوضة دائماً'
                                  : 'غير مفعّلة',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: granted
                                ? AppColors.deepEmerald
                                : AppColors.fatHighRed,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (!granted)
                        TextButton(
                          onPressed: onRequest,
                          child: Text(permDenied ? 'الإعدادات' : 'تفعيل الآن'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
