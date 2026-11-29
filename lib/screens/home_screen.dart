import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../services/update_service.dart';
import '../widgets/update_dialog.dart';
import '../widgets/app_drawer.dart';
import 'lessons_summaries_screen.dart';
import 'interactive_quizzes_screen.dart';
import 'library_screen.dart';
import 'school_bag_screen.dart';
import 'study_schedule_screen.dart';
import 'study_notes_screen.dart';
import 'quiz_screen.dart';
import 'flashcards_screen.dart';
import 'search_screen.dart';
import 'about_screen.dart';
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
  int _dailyProgress = 0; // نسبة الإنجاز اليومي
  final int _currentBannerPage = 0;

  final List<_HomeMenuItem> _menuItems = [
    _HomeMenuItem(
      icon: Icons.auto_stories_rounded,
      title: 'الدروس والملخصات',
      builder: () => const LessonsSummariesScreen(),
    ),
    _HomeMenuItem(
      icon: Icons.menu_book_rounded,
      title: 'الكتب والامتحانات',
      builder: () => const LibraryScreen(),
    ),
    _HomeMenuItem(
      icon: Icons.assignment_turned_in_rounded,
      title: 'الاختبارات التفاعلية',
      builder: () => const InteractiveQuizzesScreen(),
    ),
    _HomeMenuItem(
      icon: Icons.backpack_rounded,
      title: 'الحقيبة المدرسية',
      builder: () => const SchoolBagScreen(),
    ),
    _HomeMenuItem(
      icon: Icons.calendar_month_rounded,
      title: 'الجداول الدراسية',
      builder: () => const StudyScheduleScreen(),
    ),
    _HomeMenuItem(
      icon: Icons.edit_note_rounded,
      title: 'ملاحظات',
      builder: () => const StudyNotesScreen(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _silentAutoCheckUpdate();
    });
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _dailyProgress = prefs.getInt('daily_progress') ?? 0;
    });
  }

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

        UpdateDialog.show(
          context,
          currentVersion: result.currentVersion,
          releaseInfo: result.latestRelease!,
        );
      }
    } catch (_) {
      // تجاهل أخطاء الشبكة
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        // القائمة الجانبية (Drawer) المطابقة للتصميم
        endDrawer: const AppDrawer(),
        appBar: AppBar(
          title: const Text(
            'رفيق الطالب',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: 0.3),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.person_outline_rounded, color: Colors.white, size: 26),
            tooltip: 'الملف الشخصي',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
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
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 28),
                tooltip: 'القائمة الرئيسية',
                onPressed: () {
                  Scaffold.of(context).openEndDrawer();
                },
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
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
                      Icon(Icons.system_update_alt_rounded, color: Colors.amber.shade800, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'يتوفر تحديث جديد (${_availableUpdate!.tagName})!',
                          style: TextStyle(
                            fontSize: 13,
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
                        child: Text(
                          'تحديث',
                          style: TextStyle(
                            color: Colors.amber.shade900,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // بطاقة معدل الإنجاز اليومي (مطابقة للصورة 3)
              _buildDailyProgressCard(),
              const SizedBox(height: 8),

              // مؤشرات التمرير (dots)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) => _buildDot(i == _currentBannerPage)),
              ),
              const SizedBox(height: 20),

              // شبكة القائمة الرئيسية (6 عناصر في عمودين) مطابقة للصورة 3
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _menuItems.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.15,
                ),
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => item.builder()),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF242424),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.softRedTint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              item.icon,
                              color: AppTheme.primaryMaroon,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E1E1E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // أزرار الأدوات الإضافية (بطاقات صغيرة)
              _buildQuickAccessRow(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// بطاقة معدل الإنجاز اليومي المطابقة للتصميم (الصورة 3)
  Widget _buildDailyProgressCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: AppTheme.primaryMaroon,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryMaroon.withAlpha(40),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // الحلقة الدائرية لنسبة الإنجاز
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    value: _dailyProgress / 100,
                    strokeWidth: 7,
                    color: Colors.white,
                    backgroundColor: Colors.white.withAlpha(40),
                  ),
                ),
                Text(
                  '$_dailyProgress%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          // النصوص وزر ابدأ المذاكرة
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'معدل إنجازك اليومي',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryMaroon,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizScreen()));
                    },
                    child: const Text(
                      'ابدأ المذاكرة الآن',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// أزرار الأدوات السريعة
  Widget _buildQuickAccessRow() {
    final tools = [
      {'icon': Icons.timer_outlined, 'label': 'مؤقت بومودورو', 'screen': const PomodoroScreen()},
      {'icon': Icons.style_outlined, 'label': 'بطاقات ذكية', 'screen': const FlashcardsScreen()},
      {'icon': Icons.search_rounded, 'label': 'بحث', 'screen': const SearchScreen()},
      {'icon': Icons.info_outline, 'label': 'عن التطبيق', 'screen': const AboutScreen()},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'أدوات سريعة',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
        ),
        const SizedBox(height: 10),
        Row(
          children: tools.map((tool) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => tool['screen'] as Widget),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppTheme.softBlueTint,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.softBlueBorder, width: 1),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(tool['icon'] as IconData, color: AppTheme.primaryMaroon, size: 24),
                        const SizedBox(height: 6),
                        Text(
                          tool['label'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.primaryMaroon),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDot(bool active) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: active ? 10 : 8,
      height: active ? 10 : 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? AppTheme.primaryMaroon : Colors.grey.shade300,
      ),
    );
  }
}

class _HomeMenuItem {
  final IconData icon;
  final String title;
  final Widget Function() builder;

  const _HomeMenuItem({
    required this.icon,
    required this.title,
    required this.builder,
  });
}
