import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/update_service.dart';
import '../widgets/update_dialog.dart';
import 'dashboard_screen.dart';
import 'library_screen.dart';
import 'about_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _autoCheckUpdates = true;
  bool _isCheckingUpdate = false;
  String _appVersion = '1.0.1';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final auto = await UpdateService.isAutoCheckEnabled();
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _autoCheckUpdates = auto;
          _appVersion = info.version;
        });
      }
    } catch (_) {}
  }

  Future<void> _checkUpdateNow() async {
    setState(() => _isCheckingUpdate = true);
    final result = await UpdateService().checkForUpdate();
    if (!mounted) return;
    setState(() => _isCheckingUpdate = false);

    if (result.status == UpdateStatus.updateAvailable && result.latestRelease != null) {
      UpdateDialog.show(
        context,
        currentVersion: result.currentVersion,
        releaseInfo: result.latestRelease!,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF1B5E20),
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text('أنت تستخدم أحدث إصدار بالفعل (v$_appVersion)!'),
              ),
            ],
          ),
          action: SnackBarAction(
            label: 'زيارة GitHub',
            textColor: Colors.amber,
            onPressed: () {
              launchUrl(
                Uri.parse('https://github.com/IbrIx-ibra7im/RafiqAltaalib'),
                mode: LaunchMode.externalApplication,
              );
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات العامة'),
        centerTitle: true,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          // لوحة التحكم - زر بارز ومميز
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DashboardScreen()),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.white24,
                        radius: 24,
                        child: Icon(Icons.admin_panel_settings, color: Colors.white, size: 28),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الدخول إلى لوحة التحكم',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'إدارة المحتوى والمستندات والإحصائيات الأكاديمية',
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // قسم المستندات والحقيبة
          _buildSectionHeader('المستندات والمكتبة'),
          _buildCardGroup([
            ListTile(
              leading: const Icon(Icons.folder_shared_outlined, color: Color(0xFFE65100)),
              title: const Text('حقيبة الطالب ورفع ملفات PDF', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: const Text('إدارة وتصفح المذكرات والكتب والمستندات المحفوظة.', style: TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LibraryScreen()),
                );
              },
            ),
          ]),

          const SizedBox(height: 20),

          // قسم التحديثات
          _buildSectionHeader('نظام التحديثات المباشرة (GitHub)'),
          _buildCardGroup([
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              secondary: const Icon(Icons.autorenew, color: Color(0xFF1B5E20)),
              title: const Text('فحص التحديثات تلقائياً', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: const Text('التحقق بهدوء في الخلفية وإعلامك عند توفر إصدار جديد.', style: TextStyle(fontSize: 12)),
              value: _autoCheckUpdates,
              activeTrackColor: const Color(0xFF1B5E20),
              onChanged: (val) async {
                setState(() => _autoCheckUpdates = val);
                await UpdateService.setAutoCheckEnabled(val);
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: _isCheckingUpdate
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1B5E20)),
                    )
                  : const Icon(Icons.system_update_alt, color: Color(0xFF1B5E20)),
              title: const Text('البحث عن تحديثات الآن', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text('الإصدار الحالي مثبت: v$_appVersion', style: const TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: _isCheckingUpdate ? null : _checkUpdateNow,
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.open_in_browser, color: Color(0xFF0277BD)),
              title: const Text('صفحة المستودع الرسمية على GitHub', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: const Text('الانتقال المباشر إلى https://github.com/IbrIx-ibra7im/RafiqAltaalib', style: TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.launch, size: 16),
              onTap: () {
                launchUrl(
                  Uri.parse('https://github.com/IbrIx-ibra7im/RafiqAltaalib'),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
          ]),

          const SizedBox(height: 20),

          // قسم التطبيق والمعلومات
          _buildSectionHeader('عن التطبيق'),
          _buildCardGroup([
            ListTile(
              leading: const Icon(Icons.info_outline, color: Color(0xFF2E7D32)),
              title: const Text('نبذة عن رفيق الطالب', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: const Text('الرؤية والرسالة والأهداف التعليمية للمنصة.', style: TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                );
              },
            ),
          ]),

          const SizedBox(height: 30),

          Center(
            child: Text(
              'رفيق الطالب • الإصدار v$_appVersion',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, right: 4),
      child: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
      ),
    );
  }

  Widget _buildCardGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}
