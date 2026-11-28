import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../data/exam_dataset.dart';
import '../services/update_service.dart';
import '../widgets/update_dialog.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _appVersion = '1.0.0';
  bool _isCheckingUpdate = false;
  bool _autoCheckUpdates = true;

  @override
  void initState() {
    super.initState();
    _loadAppInfoAndSettings();
  }

  Future<void> _loadAppInfoAndSettings() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final autoCheck = await UpdateService.isAutoCheckEnabled();
      if (mounted) {
        setState(() {
          _appVersion = info.version;
          _autoCheckUpdates = autoCheck;
        });
      }
    } catch (_) {}
  }

  Future<void> _manualCheckForUpdate() async {
    setState(() {
      _isCheckingUpdate = true;
    });

    final service = UpdateService();
    final result = await service.checkForUpdate();

    if (!mounted) return;

    setState(() {
      _isCheckingUpdate = false;
    });

    if (result.status == UpdateStatus.updateAvailable && result.latestRelease != null) {
      UpdateDialog.show(
        context,
        currentVersion: result.currentVersion,
        releaseInfo: result.latestRelease!,
      );
    } else if (result.status == UpdateStatus.upToDate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF1B5E20),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'أنت تستخدم أحدث إصدار بالفعل (${result.currentVersion})! 👍',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.orange.shade800,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  result.errorMessage ?? 'تعذر جلب التحديثات حالياً.',
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = ExamDataset.metaData;

    return Scaffold(
      appBar: AppBar(
        title: const Text('عن الامتحان والمقرر'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // University Badge Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.account_balance, size: 48, color: Colors.white),
                  const SizedBox(height: 12),
                  Text(
                    meta.university,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    meta.college,
                    style: const TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      meta.semester,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Official Course Info Card
            _buildSectionCard(
              title: 'بيانات ورقة الامتحان الرسمية',
              icon: Icons.description,
              children: [
                _buildInfoRow('المقرر الدراسي:', meta.courseName),
                _buildInfoRow('أستاذ المقرر:', meta.instructor),
                _buildInfoRow('جلسة الامتحان:', meta.examSession),
                _buildInfoRow('الزمن المخصص:', meta.duration),
                _buildInfoRow('عدد صفحات الامتحان:', '4 صفحات'),
                _buildInfoRow('مجموع الأسئلة:', '4 أسئلة رئيسية تضم 27 سؤالاً فرعياً'),
              ],
            ),

            const SizedBox(height: 16),

            // System Updates Card (نظام التحديثات الجديد)
            _buildSectionCard(
              title: 'تحديثات وإصدار التطبيق (GitHub Releases)',
              icon: Icons.system_update_alt,
              children: [
                _buildInfoRow('الإصدار المثبت:', 'v$_appVersion'),
                _buildInfoRow('مستودع المشروع:', 'GitHub: RafiqAltaalib'),
                const Divider(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'فحص التحديثات تلقائياً عند الإقلاع',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'التحقق بصمت في الخلفية وتنبيهك عند توفر إصدار جديد.',
                    style: TextStyle(fontSize: 11),
                  ),
                  value: _autoCheckUpdates,
                  activeTrackColor: const Color(0xFF1B5E20),
                  onChanged: (val) async {
                    setState(() {
                      _autoCheckUpdates = val;
                    });
                    await UpdateService.setAutoCheckEnabled(val);
                  },
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: _isCheckingUpdate
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh, size: 18),
                    label: Text(
                      _isCheckingUpdate ? 'جاري الفحص الآن...' : 'البحث عن تحديثات الآن',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _isCheckingUpdate ? null : _manualCheckForUpdate,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Study Advice Card
            _buildSectionCard(
              title: 'إرشادات ونصائح لمذاكرة تصنيف النبات (1)',
              icon: Icons.tips_and_updates,
              children: const [
                Text(
                  '1. التركيز على تاريخ علم التصنيف والمراحل الانتقالية من النظم الاصطناعية (لينيوس وثيوفراستوس) إلى النظم الطبيعية (دي جوسييه وراي) ثم النظم التطورية (آيشلر وإنجلر).',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
                SizedBox(height: 8),
                Text(
                  '2. إتقان المصطلحات التصنيفية بدقة (علم التصنيف، التسمية الثنائية، التصنيف الطبيعي والمظهري).',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
                SizedBox(height: 8),
                Text(
                  '3. حفظ تركيب شعرة القطن (الكيوتيكل، الجدار الابتدائي، الجدار الثانوي، واللومن) وأثر التلافيف في الغزل.',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
                SizedBox(height: 8),
                Text(
                  '4. استيعاب الصفات التكافلية الحيوية (الميكوريزا في الموالح، وبكتيريا الرايزوبيوم في الفصيلة الفراشية وشجرة الهشاب).',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF1B5E20), size: 22),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
