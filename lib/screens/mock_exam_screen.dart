import 'dart:async';
import 'package:flutter/material.dart';
import '../data/exam_dataset.dart';
import '../models/exam_models.dart';

class MockExamScreen extends StatefulWidget {
  const MockExamScreen({super.key});

  @override
  State<MockExamScreen> createState() => _MockExamScreenState();
}

class _MockExamScreenState extends State<MockExamScreen> {
  bool _examStarted = false;
  bool _examSubmitted = false;

  int _remainingSeconds = 0;
  Timer? _timer;

  final Map<String, dynamic> _userAnswers = {};
  final Map<String, bool> _selfScoredQuestions = {}; // questionId -> mastered?

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startExam(int minutes) {
    setState(() {
      _remainingSeconds = minutes * 60;
      _examStarted = true;
      _examSubmitted = false;
      _userAnswers.clear();
      _selfScoredQuestions.clear();
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
        _submitExam(autoSubmit: true);
      }
    });
  }

  void _submitExam({bool autoSubmit = false}) {
    _timer?.cancel();
    setState(() {
      _examSubmitted = true;
    });

    if (autoSubmit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('انتهى الوقت المحدد للامتحان! تم إرسال الإجابات تلقائياً.')),
      );
    }
  }

  String _formatTime(int totalSec) {
    final hours = (totalSec ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSec % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSec % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final meta = ExamDataset.metaData;

    if (!_examStarted) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('محاكي الامتحان الكامل'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Official Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.green.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'رفيق الطالب',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text('محاكي الامتحان الشامل والتقييم الذاتي', style: TextStyle(color: Colors.grey[700])),
                    const SizedBox(height: 10),
                    const Text(
                      'بنك أسئلة وتدريبات المهارات الجامعية والتفوق',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildBadge(Icons.subject, meta.courseName),
                        _buildBadge(Icons.timer, 'الزمن الأصلي: ${meta.duration}'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'اختر مدة المحاكاة للبدء:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              _buildDurationOption(
                title: 'الامتحان الرسمي الكامل (3 ساعات)',
                subtitle: 'نفس زمن جلسة الامتحان الأصلية المحددة في الورقة (180 دقيقة)',
                minutes: 180,
                icon: Icons.hourglass_full,
              ),

              const SizedBox(height: 10),

              _buildDurationOption(
                title: 'تحدي سريع (45 دقيقة)',
                subtitle: 'للمراجعة السريعة وحل جميع الأسئلة تحت ضغط زمني مركز',
                minutes: 45,
                icon: Icons.flash_on,
              ),

              const SizedBox(height: 10),

              _buildDurationOption(
                title: 'جلسة تدريب مرنة (15 دقيقة)',
                subtitle: 'مرور فوري وسريع على أهم أجزاء الأسئلة',
                minutes: 15,
                icon: Icons.timer_outlined,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('محاكي الامتحان الكامل - رفيق الطالب', style: TextStyle(fontSize: 15)),
            Text(
              _examSubmitted ? 'نموذج التصحيح والتقييم' : 'الوقت المتبقي: ${_formatTime(_remainingSeconds)}',
              style: TextStyle(
                fontSize: 12,
                color: _remainingSeconds < 300 && !_examSubmitted ? Colors.redAccent : Colors.white70,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          if (!_examSubmitted)
            TextButton.icon(
              icon: const Icon(Icons.send, color: Colors.white, size: 18),
              label: const Text('تسليم', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('تأكيد تسليم الامتحان'),
                    content: const Text('هل أنت متأكد من رغبتك في تسليم الورقة وعرض نموذج الإجابة والتصحيح؟'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _submitExam();
                        },
                        child: const Text('تسليم الآن'),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_examSubmitted) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.check_circle_outline, color: Colors.green, size: 36),
                    const SizedBox(height: 8),
                    const Text(
                      'تم الانتهاء من الامتحان بنجاح!',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'استعرض الآن كل سؤال وقارن إجابتك بالحل النموذجي المعتمد أدناه.',
                      style: TextStyle(fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Render all sections matching the original exam paper
            ...ExamDataset.sections.map((section) {
              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${section.title}: ${section.subtitle}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1565C0),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              section.totalMarks,
                              style: const TextStyle(color: Colors.white, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...section.questions.map((q) => _buildMockQuestionItem(q)),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMockQuestionItem(QuestionItem q) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                q.sectionNumber,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Color(0xFF1565C0),
                ),
              ),
              const Spacer(),
              if (_examSubmitted)
                IconButton(
                  icon: Icon(
                    _selfScoredQuestions[q.id] == true
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                    color: _selfScoredQuestions[q.id] == true ? Colors.green : Colors.grey,
                  ),
                  tooltip: 'تقييم: هل أتقنت هذا السؤال؟',
                  onPressed: () {
                    setState(() {
                      _selfScoredQuestions[q.id] = !(_selfScoredQuestions[q.id] ?? false);
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            q.prompt,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, height: 1.4),
          ),

          // Options if MCQ
          if (q.options.isNotEmpty && !_examSubmitted) ...[
            const SizedBox(height: 8),
            ...q.options.asMap().entries.map((entry) {
              final idx = entry.key;
              final opt = entry.value;
              final isSelected = _userAnswers[q.id] == idx;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    setState(() {
                      _userAnswers[q.id] = idx;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.green.withValues(alpha: 0.1) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? Colors.green : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                          size: 18,
                          color: isSelected ? Colors.green : Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            opt,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? Colors.green[900] : Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],

          // True/False controls before submit
          if (q.type == QuestionType.trueFalse && !_examSubmitted) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _userAnswers[q.id] == true ? Colors.green[100] : null,
                    ),
                    onPressed: () => setState(() => _userAnswers[q.id] = true),
                    child: const Text('صح ( ✓ )'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _userAnswers[q.id] == false ? Colors.red[100] : null,
                    ),
                    onPressed: () => setState(() => _userAnswers[q.id] = false),
                    child: const Text('خطأ ( x )'),
                  ),
                ),
              ],
            ),
          ],

          // If submitted, show model answer
          if (_examSubmitted) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الحل النموذجي المعتمد:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Color(0xFF1565C0),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    q.modelAnswer,
                    style: const TextStyle(fontSize: 13, height: 1.4, color: Color(0xFF1565C0)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDurationOption({
    required String title,
    required String subtitle,
    required int minutes,
    required IconData icon,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF1565C0).withValues(alpha: 0.1),
          child: Icon(icon, color: const Color(0xFF1565C0)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1565C0),
            foregroundColor: Colors.white,
          ),
          onPressed: () => _startExam(minutes),
          child: const Text('ابدأ'),
        ),
      ),
    );
  }

  Widget _buildBadge(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[700]),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 12, color: Colors.grey[800])),
      ],
    );
  }
}
