import 'package:flutter/material.dart';
import '../services/update_service.dart';

/// نافذة حوارية احترافية بتصميم عصري (RTL) لعرض تفاصيل التحديث الجديد
class UpdateDialog extends StatelessWidget {
  final String currentVersion;
  final AppReleaseInfo releaseInfo;

  const UpdateDialog({
    super.key,
    required this.currentVersion,
    required this.releaseInfo,
  });

  /// دالة مساعدة لفتح النافذة الحوارية بسهولة
  static Future<void> show(
    BuildContext context, {
    required String currentVersion,
    required AppReleaseInfo releaseInfo,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: UpdateDialog(
          currentVersion: currentVersion,
          releaseInfo: releaseInfo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 10,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. الترويسة (Gradient Header)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF0D47A1), Color(0xFF1E88E5)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Text(
                      '🚀',
                      style: TextStyle(fontSize: 32),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'إصدار جديد متوفر!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${releaseInfo.name} (${releaseInfo.version})',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // محتوى النافذة القابل للتمرير
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 2. شريط مقارنة الإصدارات (Version Comparison)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          // بطاقة الإصدار الحالي (رمادية)
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'الإصدار الحالي',
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    currentVersion,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // سهم الاتجاه
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.green.shade700,
                              size: 24,
                            ),
                          ),

                          // بطاقة الإصدار الجديد (خضراء بارزة)
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.green.shade400, width: 1.5),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'الإصدار الجديد',
                                    style: TextStyle(fontSize: 11, color: Color(0xFF0D47A1), fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    releaseInfo.version,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1565C0),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 3. صندوق ملاحظات الإصدار (What's New Container)
                    Row(
                      children: [
                        const Icon(Icons.new_releases_outlined, size: 18, color: Color(0xFF1565C0)),
                        const SizedBox(width: 6),
                        const Text(
                          'ما الجديد في هذا الإصدار:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1565C0),
                          ),
                        ),
                        const Spacer(),
                        if (releaseInfo.publishedAt != null)
                          Text(
                            '${releaseInfo.publishedAt!.year}/${releaseInfo.publishedAt!.month}/${releaseInfo.publishedAt!.day}',
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxHeight: 180),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FBF9),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
                      ),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Text(
                          releaseInfo.changelog,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade800,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 4. أزرار التحكم والإجراءات (Action Buttons)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // زر رئيسي: تحديث الآن (الانتقال إلى الرابط المباشر)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.open_in_browser, size: 20),
                    label: const Text(
                      'تحديث الآن (الانتقال إلى GitHub)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 2,
                    ),
                    onPressed: () {
                      UpdateService.launchUpdateUrl('https://github.com/IbrIx-ibra7im/RafiqAltaalib');
                    },
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      // زر ثانوي: صفحة الإصدار
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.open_in_new, size: 16),
                          label: const Text('صفحة الإصدار'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF0D47A1),
                            side: BorderSide(color: Colors.green.shade300),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            UpdateService.launchUpdateUrl(releaseInfo.htmlUrl);
                          },
                        ),
                      ),

                      const SizedBox(width: 10),

                      // زر نصي: لاحقاً
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.grey.shade700,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        child: const Text('لاحقاً'),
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
