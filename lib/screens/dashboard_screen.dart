import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/exam_dataset.dart';
import '../models/exam_models.dart';
import 'library_screen.dart';
import 'quiz_screen.dart';
import 'pomodoro_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _announcement = 'مرحباً بك في رفيق الطالب! نتمنى لك فصلاً دراسياً حافلاً بالتفوق والنجاح.';
  final TextEditingController _announcementController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _announcementController.text = _announcement;
  }

  @override
  void dispose() {
    _announcementController.dispose();
    super.dispose();
  }

  void _editAnnouncementDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تعديل الرسالة التوجيهية والإعلان', textAlign: TextAlign.center),
        content: TextField(
          controller: _announcementController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'اكتب رسالة التنبيه أو التوجيه هنا...',
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _announcement = _announcementController.text.trim();
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تحديث الرسالة التوجيهية بنجاح!')),
              );
            },
            child: const Text('حفظ التعديل'),
          ),
        ],
      ),
    );
  }

  void _addNewQuestionDialog() {
    final promptController = TextEditingController();
    final answerController = TextEditingController();
    bool isTrue = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('إضافة سؤال تدريبي جديد', textAlign: TextAlign.center),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('نص السؤال:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: promptController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'اكتب نص السؤال هنا...',
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('نوع الإجابة الصحيحة (صح أو خطأ):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('صح ( ✓ )'),
                      selected: isTrue,
                      onSelected: (val) => setDlgState(() => isTrue = true),
                      selectedColor: const Color(0xFF1565C0),
                      labelStyle: TextStyle(color: isTrue ? Colors.white : Colors.black87),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('خطأ ( x )'),
                      selected: !isTrue,
                      onSelected: (val) => setDlgState(() => isTrue = false),
                      selectedColor: Colors.red.shade800,
                      labelStyle: TextStyle(color: !isTrue ? Colors.white : Colors.black87),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('التفسير والشرح العلمي:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: answerController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'اكتب سبب الإجابة أو الشرح التوضيحي...',
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white),
              onPressed: () {
                if (promptController.text.trim().isNotEmpty) {
                  final newQ = QuestionItem(
                    id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                    sectionNumber: 'سؤال مخصص',
                    type: QuestionType.trueFalse,
                    prompt: promptController.text.trim(),
                    correctBoolAnswer: isTrue,
                    modelAnswer: isTrue ? '( ✓ ) العبارة صحيحة.' : '( x ) العبارة خطأ.',
                    explanation: answerController.text.trim().isNotEmpty
                        ? answerController.text.trim()
                        : 'سؤال تدريبي تم إضافته عبر لوحة التحكم.',
                    category: 'أسئلة وتدريبات مخصصة',
                  );
                  setState(() {
                    ExamDataset.trueFalseQuestions.add(newQ);
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تمت إضافة السؤال بنجاح إلى بنك الأسئلة!')),
                  );
                }
              },
              child: const Text('إضافة للبنك'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة التحكم والإدارة الأكاديمية'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Welcome Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.dashboard_customize, size: 32, color: Colors.white),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'لوحة التحكم والمتابعة',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'إدارة المحتوى، فحص الإحصائيات، وتوجيه الطلاب',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Statistics Grid
            Row(
              children: [
                _buildStatTile(
                  title: 'إجمالي الأسئلة',
                  value: '${ExamDataset.allQuestions.length}',
                  icon: Icons.quiz,
                  color: const Color(0xFF0D47A1),
                ),
                const SizedBox(width: 12),
                _buildStatTile(
                  title: 'أقسام المراجعة',
                  value: '${ExamDataset.sections.length}',
                  icon: Icons.layers,
                  color: const Color(0xFF0277BD),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatTile(
                  title: 'المستندات في الحقيبة',
                  value: '${ExamDataset.defaultLibraryPdfs.length}',
                  icon: Icons.picture_as_pdf,
                  color: const Color(0xFFE65100),
                ),
                const SizedBox(width: 12),
                _buildStatTile(
                  title: 'بطاقات الاستذكار',
                  value: '${ExamDataset.flashcards.length}',
                  icon: Icons.style,
                  color: const Color(0xFF6A1B9A),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Announcement Banner
            Card(
              elevation: 1.5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.campaign, color: Color(0xFF1565C0)),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'الرسالة التوجيهية الحالية للطلاب:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20, color: Color(0xFF1565C0)),
                          onPressed: _editAnnouncementDialog,
                          tooltip: 'تعديل الرسالة',
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    Text(
                      _announcement,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade800, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Quick Management Actions
            const Text(
              'إجراءات إدارة المحتوى والمستندات',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _buildActionCard(
              title: 'إدارة حقيبة المستندات ورفع ملفات PDF',
              subtitle: 'فتح المكتبة الرقمية وإضافة مراجع وكتب بصيغة PDF.',
              icon: Icons.folder_shared,
              color: const Color(0xFFE65100),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LibraryScreen()),
                );
              },
            ),

            const SizedBox(height: 10),

            _buildActionCard(
              title: 'مؤقت بومودورو للتركيز وإدارة وقت المذاكرة',
              subtitle: 'جلسات عمل مركزة 25 دقيقة واستراحات لتجديد النشاط.',
              icon: Icons.timer_outlined,
              color: const Color(0xFFC2185B),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PomodoroScreen()),
                );
              },
            ),

            const SizedBox(height: 10),

            _buildActionCard(
              title: 'إضافة سؤال تدريبي جديد إلى البنك',
              subtitle: 'توسيع بنك الأسئلة بأسئلة وملاحظات تفاعلية مخصصة.',
              icon: Icons.add_circle_outline,
              color: const Color(0xFF1565C0),
              onTap: _addNewQuestionDialog,
            ),

            const SizedBox(height: 10),

            _buildActionCard(
              title: 'بدء اختبار تقييمي سريع',
              subtitle: 'فحص بنك الأسئلة والتأكد من إجابات الاختبار التفاعلي.',
              icon: Icons.play_circle_outline,
              color: const Color(0xFF0277BD),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuizScreen()),
                );
              },
            ),

            const SizedBox(height: 10),

            _buildActionCard(
              title: 'مستودع المشروع وإدارة الإصدارات (GitHub)',
              subtitle: 'الانتقال المباشر لصفحة المستودع وإدارة التحديثات والأكواد.',
              icon: Icons.code,
              color: const Color(0xFF0D47A1),
              onTap: () {
                launchUrl(
                  Uri.parse('https://github.com/IbrIx-ibra7im/RafiqAltaalib'),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade800, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: onTap,
      ),
    );
  }
}
