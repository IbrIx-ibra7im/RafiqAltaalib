import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../screens/home_screen.dart';
import '../screens/lessons_summaries_screen.dart';
import '../screens/interactive_quizzes_screen.dart';
import '../screens/library_screen.dart';
import '../screens/school_bag_screen.dart';
import '../screens/study_schedule_screen.dart';
import '../screens/study_notes_screen.dart';
import '../screens/pomodoro_screen.dart';
import '../screens/flashcards_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/login_screen.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String _userName = 'طالب العلم';
  String _userEmail = 'student@rafiq.app';

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? 'طالب العلم';
      _userEmail = prefs.getString('user_email') ?? 'student@rafiq.app';
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            // ترويسة القائمة الجانبية
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
              decoration: const BoxDecoration(
                color: AppTheme.primaryMaroon,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(30),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const CircleAvatar(
                          radius: 28,
                          backgroundColor: AppTheme.softRedTint,
                          child: Icon(Icons.person, color: AppTheme.primaryMaroon, size: 34),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _userName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _userEmail,
                              style: TextStyle(
                                color: Colors.white.withAlpha(210),
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.local_fire_department, color: Colors.amberAccent, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'سلسلة المذاكرة: 5 أيام متتالية 🔥',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // بنود القائمة
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _drawerItem(
                    icon: Icons.home_rounded,
                    title: 'الرئيسية (رفيق الطالب)',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.auto_stories_rounded,
                    title: 'الدروس والملخصات',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const LessonsSummariesScreen()));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.assignment_turned_in_rounded,
                    title: 'الاختبارات التفاعلية',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const InteractiveQuizzesScreen()));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.menu_book_rounded,
                    title: 'الكتب والامتحانات (المكتبة)',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen()));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.backpack_rounded,
                    title: 'الحقيبة المدرسية',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const SchoolBagScreen()));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.calendar_month_rounded,
                    title: 'الجداول الدراسية',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const StudyScheduleScreen()));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.edit_note_rounded,
                    title: 'دفتر الملاحظات',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const StudyNotesScreen()));
                    },
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  _drawerItem(
                    icon: Icons.timer_outlined,
                    title: 'مؤقت بومودورو للتركيز',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const PomodoroScreen()));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.style_outlined,
                    title: 'البطاقات التعليمية الذكية',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const FlashcardsScreen()));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.dashboard_outlined,
                    title: 'لوحة التحكم والإعلانات',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.settings_outlined,
                    title: 'الإعدادات العامة',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                    },
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  _drawerItem(
                    icon: Icons.logout_rounded,
                    title: 'تسجيل الخروج',
                    color: Colors.red.shade700,
                    onTap: _logout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppTheme.primaryMaroon, size: 24),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: color ?? AppTheme.textDark,
        ),
      ),
      onTap: onTap,
    );
  }
}
