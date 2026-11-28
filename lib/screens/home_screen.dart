import 'package:flutter/material.dart';
import '../data/exam_dataset.dart';
import '../services/update_service.dart';
import '../widgets/update_dialog.dart';
import 'model_answers_screen.dart';
import 'quiz_screen.dart';
import 'flashcards_screen.dart';
import 'mock_exam_screen.dart';
import 'search_screen.dart';
import 'about_screen.dart';
import 'library_screen.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';
import 'pomodoro_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppReleaseInfo? _availableUpdate;
  String _currentAppVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _silentAutoCheckUpdate();
    });
  }

  /// فحص تلقائي صامت للتحديثات عند الإقلاع دون إزعاج المستخدم
  Future<void> _silentAutoCheckUpdate() async {
    try {
      final isAutoCheckEnabled = await UpdateService.isAutoCheckEnabled();
      if (!isAutoCheckEnabled || !mounted) return;

      final result = await UpdateService().checkForUpdate();
      if (!mounted) return;

      if (result.status == UpdateStatus.updateAvailable && result.latestRelease != null) {
        setState(() {
          _availableUpdate = result.latestRelease;
          _currentAppVersion = result.currentVersion;
        });

        // إظهار نافذة التحديث الاحترافية
        UpdateDialog.show(
          context,
          currentVersion: result.currentVersion,
          releaseInfo: result.latestRelease!,
        );
      }
    } catch (_) {
      // تجاهل أخطاء الشبكة أثناء الفحص الصامت لعدم إزعاج المستخدم
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = ExamDataset.metaData;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'رفيق الطالب',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          if (_availableUpdate != null)
            IconButton(
              icon: const Badge(
                label: Text('جديد'),
                backgroundColor: Colors.amber,
                child: Icon(Icons.system_update, color: Colors.white),
              ),
              tooltip: 'تحديث جديد متوفر!',
              onPressed: () {
                UpdateDialog.show(
                  context,
                  currentVersion: _currentAppVersion,
                  releaseInfo: _availableUpdate!,
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.dashboard_customize_outlined),
            tooltip: 'لوحة التحكم',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'الإعدادات',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'بحث في الأسئلة',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'عن تطبيق رفيق الطالب والتحديثات',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // شريط إشعار بوجود تحديث جديد إن وجد
            if (_availableUpdate != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.amber.shade600),
                ),
                child: Row(
                  children: [
                    const Text('🚀', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'إصدار جديد متوفر الآن (${_availableUpdate!.version})! اضغط للتحميل.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        UpdateDialog.show(
                          context,
                          currentVersion: _currentAppVersion,
                          releaseInfo: _availableUpdate!,
                        );
                      },
                      child: const Text('عرض', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ],

            // University & Exam Header Banner
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.eco, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meta.university,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${meta.college} • ${meta.semester}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white30, height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildHeaderTag(Icons.school, 'المهارات الجامعية'),
                      _buildHeaderTag(Icons.timer_outlined, 'الزمن: 3 ساعات'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildHeaderTag(Icons.verified, 'حلول نموذجية وشروح'),
                      _buildHeaderTag(Icons.quiz_outlined, 'اختبارات تفاعلية'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Quick Stats Row
            Row(
              children: [
                _buildStatCard(
                  context,
                  title: 'إجمالي الأسئلة',
                  value: '${ExamDataset.allQuestions.length}',
                  icon: Icons.format_list_numbered,
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(width: 10),
                _buildStatCard(
                  context,
                  title: 'أقسام الامتحان',
                  value: '${ExamDataset.sections.length}',
                  icon: Icons.layers_outlined,
                  color: const Color(0xFFE65100),
                ),
                const SizedBox(width: 10),
                _buildStatCard(
                  context,
                  title: 'بطاقات الحفظ',
                  value: '${ExamDataset.flashcards.length}',
                  icon: Icons.style_outlined,
                  color: const Color(0xFF00695C),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Main Action Cards
            const Text(
              'أدوات الدراسة والمراجعة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            _buildActionTile(
              context,
              title: 'حقيبة الطالب والمكتبة الرقمية (PDF)',
              subtitle: 'ارفع وتصفح مذكراتك وكتبك بصيغة PDF وأنشئ مكتبتك الدراسية الخاصة.',
              icon: Icons.folder_shared,
              color: const Color(0xFFE65100),
              badge: 'رفع وتصفح PDF',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LibraryScreen()),
                );
              },
            ),

            const SizedBox(height: 12),

            _buildActionTile(
              context,
              title: 'لوحة التحكم والمتابعة (Dashboard)',
              subtitle: 'متابعة الإحصائيات الأكاديمية وإدارة المحتوى والرسائل التوجيهية.',
              icon: Icons.admin_panel_settings,
              color: const Color(0xFF00695C),
              badge: 'لوحة التحكم',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DashboardScreen()),
                );
              },
            ),

            const SizedBox(height: 12),

            _buildActionTile(
              context,
              title: 'الحلول النموذجية والشروحات التأسيسية',
              subtitle: 'استعراض بنك الأسئلة كاملاً بجميع أجزائه مع إجابات نموذجية وتفسيرات علمية عميقة.',
              icon: Icons.menu_book,
              color: const Color(0xFF1B5E20),
              badge: 'شامل ومفصل',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ModelAnswersScreen()),
                );
              },
            ),

            const SizedBox(height: 12),

            _buildActionTile(
              context,
              title: 'الاختبار التفاعلي الذكي (Quiz)',
              subtitle: 'تدرب على أسئلة الصواب والخطأ، الاختيار من متعدد، وإكمال الفراغات مع تصحيح فوري.',
              icon: Icons.check_circle_outline,
              color: const Color(0xFF0277BD),
              badge: 'تفاعلي فوري',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuizScreen()),
                );
              },
            ),

            const SizedBox(height: 12),

            _buildActionTile(
              context,
              title: 'محاكي الامتحان الكامل (Mock Exam)',
              subtitle: 'خُض تجربة الامتحان الواقعية بالمؤقت الزمني (3 ساعات أو مخصص) ونموذج تقييم الدرجات.',
              icon: Icons.timer,
              color: const Color(0xFFBF360C),
              badge: 'محاكاة رسمية',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MockExamScreen()),
                );
              },
            ),

            const SizedBox(height: 12),

            _buildActionTile(
              context,
              title: 'بطاقات الاسترجاع السريع (Flashcards)',
              subtitle: 'مراجعة بصرية للمصطلحات، استراتيجيات المذاكرة، وأساليب إدارة الوقت.',
              icon: Icons.flip_to_back,
              color: const Color(0xFF6A1B9A),
              badge: 'تثبيت الحفظ',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FlashcardsScreen()),
                );
              },
            ),

            const SizedBox(height: 12),

            _buildActionTile(
              context,
              title: 'مؤقت بومودورو للتركيز والمذاكرة (Pomodoro)',
              subtitle: 'جلسات تركيز 25 دقيقة تعقبها استراحات منتظمة لكسر التسويف والحفاظ على الطاقة الذهنية.',
              icon: Icons.timer_outlined,
              color: const Color(0xFFC2185B),
              badge: 'مؤقت المذاكرة',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PomodoroScreen()),
                );
              },
            ),

            const SizedBox(height: 24),

            // Exam Sections Grid / List
            const Text(
              'أقسام بنك الأسئلة والمراجعة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            ...ExamDataset.sections.map((section) {
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
                    child: Text(
                      section.id.split('_').last,
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    section.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text(
                    '${section.subtitle}\nالدرجات: ${section.totalMarks}',
                    style: TextStyle(color: Colors.grey[700], fontSize: 13),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  isThreeLine: true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ModelAnswersScreen(initialSectionId: section.id),
                      ),
                    );
                  },
                ),
              );
            }),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderTag(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 15),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[800],
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String badge,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
