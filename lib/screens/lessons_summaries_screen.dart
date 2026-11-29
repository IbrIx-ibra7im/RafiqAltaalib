import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../data/subjects_data.dart';
import 'model_answers_screen.dart';
import 'subject_lessons_screen.dart';

class LessonsSummariesScreen extends StatefulWidget {
  const LessonsSummariesScreen({super.key});

  @override
  State<LessonsSummariesScreen> createState() => _LessonsSummariesScreenState();
}

class _LessonsSummariesScreenState extends State<LessonsSummariesScreen> {
  final Set<String> _downloadedSubjects = {};

  @override
  void initState() {
    super.initState();
    _loadDownloadedStatus();
  }

  Future<void> _loadDownloadedStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final downloaded = prefs.getStringList('downloaded_subjects') ?? [];
    setState(() {
      _downloadedSubjects.addAll(downloaded);
    });
  }

  Future<void> _handleSubjectTap(SubjectItem subject) async {
    // التحقق مما إذا كانت المادة محملة محلياً للمذاكرة بدون إنترنت
    final isDownloaded = _downloadedSubjects.contains(subject.id);

    if (isDownloaded) {
      // فتح شاشة الدروس والملخصات مباشرة
      _openSubjectLessons(subject);
      return;
    }

    // إظهار نافذة تأكيد التحميل المطابقة للشكل المطلوب تماماً في الصورة 1
    _showDownloadConfirmationDialog(subject);
  }

  void _showDownloadConfirmationDialog(SubjectItem subject) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          backgroundColor: const Color(0xFFF4F8FD),
          insetPadding: const EdgeInsets.symmetric(horizontal: 32),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 26.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // عنوان النافذة
                const Text(
                  'تحميل دروس المادة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF222222),
                  ),
                ),
                const SizedBox(height: 18),
                // نص الرسالة المطابق للصورة 1
                Text(
                  'مادة ${subject.name} تتطلب تحميل ملف الدروس لأول مرة لتتمكن من تصفحها بدون إنترنت لاحقاً. هل تود التحميل الآن؟',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2A2A2A),
                  ),
                ),
                const SizedBox(height: 28),
                // أزرار العمليات (تحميل | إلغاء)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // زر إلغاء
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.primaryMaroon,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      ),
                      child: const Text(
                        'إلغاء',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryMaroon,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // زر تحميل المطابق للصورة
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryMaroon,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _startDownloadSimulation(subject);
                      },
                      child: const Text(
                        'تحميل',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _startDownloadSimulation(SubjectItem subject) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'جارٍ تحميل دروس المادة...',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(
                    color: AppTheme.primaryMaroon,
                    backgroundColor: Color(0xFFBBDEFB),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'يتم الآن حفظ ملخصات ${subject.name} للعمل بدون إنترنت',
                    style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    // محاكاة التحميل السريع
    Future.delayed(const Duration(milliseconds: 1200), () async {
      final prefs = await SharedPreferences.getInstance();
      _downloadedSubjects.add(subject.id);
      await prefs.setStringList('downloaded_subjects', _downloadedSubjects.toList());

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop(); // إغلاق نافذة التقدم

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تحميل دروس ${subject.name} بنجاح! متاحة الآن بدون إنترنت.'),
          backgroundColor: AppTheme.primaryMaroon,
        ),
      );

      _openSubjectLessons(subject);
    });
  }

  void _openSubjectLessons(SubjectItem subject) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubjectLessonsScreen(subject: subject),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            'الدروس والملخصات',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 26),
              tooltip: 'الإحصائيات ونسب الإنجاز',
              onPressed: () {
                _showStatisticsBottomSheet();
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // بطاقة التمييز العلوية (ملخصات المراجعة النهائية) المطابقة للصورة 1
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ModelAnswersScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 22.0),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryMaroon,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryMaroon.withAlpha(50),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // نصوص البطاقة
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'ملخصات المراجعة النهائية',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'قم بمراجعة أهم ملخصات الدروس والامتحانات النهائية.',
                              style: TextStyle(
                                color: Color(0xFFE3F2FD),
                                fontSize: 13.5,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      // أيقونة الملاحظة / المهام داخل مربع شبه شفاف
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(35),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.assignment_turned_in_rounded,
                          color: Colors.white,
                          size: 34,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // شبكة المواد الدراسية (مصفوفة عمودين مطابقة للصورة 1)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: SubjectsData.allSubjects.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.25,
                ),
                itemBuilder: (context, index) {
                  final subject = SubjectsData.allSubjects[index];
                  final isDownloaded = _downloadedSubjects.contains(subject.id);

                  return InkWell(
                    onTap: () => _handleSubjectTap(subject),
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
                      child: Stack(
                        children: [
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10.0),
                              child: Text(
                                subject.name,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E1E1E),
                                ),
                              ),
                            ),
                          ),
                          if (isDownloaded)
                            const Positioned(
                              top: 8,
                              left: 8,
                              child: Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFF0D47A1),
                                size: 18,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showStatisticsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(22.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'إحصائيات تحميل الدروس والمذاكرة',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryMaroon),
            ),
            const SizedBox(height: 18),
            ListTile(
              leading: const Icon(Icons.download_done_rounded, color: Colors.green),
              title: const Text('المواد المحملة للعمل بدون إنترنت'),
              trailing: Text(
                '${_downloadedSubjects.length} من ${SubjectsData.allSubjects.length}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.menu_book_rounded, color: AppTheme.primaryMaroon),
              title: const Text('إجمالي الدروس التفاعلية'),
              trailing: const Text('120 درس', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryMaroon),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إغلاق', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
