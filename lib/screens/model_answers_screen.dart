import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/exam_dataset.dart';
import '../models/exam_models.dart';

class ModelAnswersScreen extends StatefulWidget {
  final String? initialSectionId;

  const ModelAnswersScreen({super.key, this.initialSectionId});

  @override
  State<ModelAnswersScreen> createState() => _ModelAnswersScreenState();
}

class _ModelAnswersScreenState extends State<ModelAnswersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Set<String> _expandedQuestionIds = {};
  final String _selectedCategoryFilter = 'الكل';

  final List<String> _tabTitles = [
    'الكل',
    'السؤال الأول',
    'السؤال الثاني',
    'السؤال الثالث',
    'السؤال الرابع',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabTitles.length, vsync: this);

    if (widget.initialSectionId != null) {
      if (widget.initialSectionId == 'sec_1') _tabController.index = 1;
      if (widget.initialSectionId == 'sec_2') _tabController.index = 2;
      if (widget.initialSectionId == 'sec_3') _tabController.index = 3;
      if (widget.initialSectionId == 'sec_4') _tabController.index = 4;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<QuestionItem> _getQuestionsForTab(int tabIndex) {
    List<QuestionItem> baseList;
    switch (tabIndex) {
      case 1:
        baseList = ExamDataset.sections[0].questions;
        break;
      case 2:
        baseList = ExamDataset.sections[1].questions;
        break;
      case 3:
        baseList = ExamDataset.sections[2].questions;
        break;
      case 4:
        baseList = ExamDataset.sections[3].questions;
        break;
      case 0:
      default:
        baseList = ExamDataset.allQuestions;
        break;
    }

    if (_selectedCategoryFilter != 'الكل') {
      return baseList
          .where((q) => q.category == _selectedCategoryFilter)
          .toList();
    }
    return baseList;
  }

  void _expandAll(List<QuestionItem> questions) {
    setState(() {
      _expandedQuestionIds.addAll(questions.map((q) => q.id));
    });
  }

  void _collapseAll() {
    setState(() {
      _expandedQuestionIds.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الحلول النموذجية للامتحان'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.amber,
          indicatorWeight: 3,
          tabs: _tabTitles.map((title) => Tab(text: title)).toList(),
          onTap: (_) => setState(() {}),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              final currentQuestions = _getQuestionsForTab(_tabController.index);
              if (value == 'expand') {
                _expandAll(currentQuestions);
              } else if (value == 'collapse') {
                _collapseAll();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'expand',
                child: Row(
                  children: [
                    Icon(Icons.unfold_more, size: 20),
                    SizedBox(width: 8),
                    Text('توسيع كافة الإجابات'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'collapse',
                child: Row(
                  children: [
                    Icon(Icons.unfold_less, size: 20),
                    SizedBox(width: 8),
                    Text('طي كافة الإجابات'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: List.generate(_tabTitles.length, (tabIndex) {
          final questions = _getQuestionsForTab(tabIndex);

          return Column(
            children: [
              // Info Banner for the section
              _buildSectionInfoBanner(tabIndex, questions.length),

              // Questions List
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    final q = questions[index];
                    final isExpanded = _expandedQuestionIds.contains(q.id);

                    return _buildQuestionCard(q, isExpanded);
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildSectionInfoBanner(int tabIndex, int count) {
    String title;
    String subtitle;
    if (tabIndex == 0) {
      title = 'بنك الأسئلة والحلول النموذجية الشاملة';
      subtitle = 'يتضمن كافة محاور الأسئلة (صح وخطأ، أكمل، تعاريف، خيارات، وشروحات مقالية)';
    } else {
      final section = ExamDataset.sections[tabIndex - 1];
      title = '${section.title}: ${section.subtitle}';
      subtitle = 'إجمالي الدرجات المخصصة: ${section.totalMarks}';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1B5E20).withValues(alpha: 0.08),
        border: Border(
          bottom: BorderSide(color: Colors.green.withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.assignment_turned_in_outlined, color: Color(0xFF1B5E20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF1B5E20),
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1B5E20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count سؤال',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(QuestionItem q, bool isExpanded) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          setState(() {
            if (isExpanded) {
              _expandedQuestionIds.remove(q.id);
            } else {
              _expandedQuestionIds.add(q.id);
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header tag & Type
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getTypeColor(q.type).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      q.sectionNumber,
                      style: TextStyle(
                        color: _getTypeColor(q.type),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      q.category,
                      style: TextStyle(
                        color: Colors.grey[800],
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: Colors.grey[600],
                    ),
                    onPressed: () {
                      setState(() {
                        if (isExpanded) {
                          _expandedQuestionIds.remove(q.id);
                        } else {
                          _expandedQuestionIds.add(q.id);
                        }
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Question Prompt
              Text(
                q.prompt,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),

              // Options preview if MCQ
              if (q.options.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: q.options.map((opt) {
                      final isCorrect = q.correctOptionIndex != null &&
                          q.options.indexOf(opt) == q.correctOptionIndex;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Row(
                          children: [
                            Icon(
                              isCorrect && isExpanded
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              size: 16,
                              color: isCorrect && isExpanded
                                  ? Colors.green
                                  : Colors.grey[500],
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                opt,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isCorrect && isExpanded
                                      ? Colors.green[800]
                                      : Colors.black87,
                                  fontWeight: isCorrect && isExpanded
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],

              // Expanded Content: Model Answer & Scientific Explanation
              if (isExpanded) ...[
                const Divider(height: 24),

                // Model Answer Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.verified, color: Color(0xFF2E7D32), size: 18),
                          SizedBox(width: 6),
                          Text(
                            'الإجابة النموذجية المعتمدة:',
                            style: TextStyle(
                              color: Color(0xFF1B5E20),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        q.modelAnswer,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B5E20),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Scientific Explanation Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F8E9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.lightGreen.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.psychology, color: Color(0xFF558B2F), size: 18),
                          SizedBox(width: 6),
                          Text(
                            'التفسير والشرح العلمي التأسيسي:',
                            style: TextStyle(
                              color: Color(0xFF33691E),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        q.explanation,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Key Points if any
                if (q.keyPoints.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'النقاط الجوهرية للحفظ والتركيز:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...q.keyPoints.map((point) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ',
                                style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold)),
                            Expanded(
                              child: Text(
                                point,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[800],
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],

                const SizedBox(height: 12),

                // Copy to Clipboard Action
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('نسخ السؤال والإجابة'),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.primary,
                        textStyle: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () {
                        final textToCopy = '''
${q.sectionNumber}
السؤال: ${q.prompt}
الإجابة النموذجية:
${q.modelAnswer}

الشرح العلمي:
${q.explanation}
''';
                        Clipboard.setData(ClipboardData(text: textToCopy));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تم نسخ إجابة ${q.sectionNumber} بنجاح!'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(QuestionType type) {
    switch (type) {
      case QuestionType.trueFalse:
        return const Color(0xFF2E7D32);
      case QuestionType.multipleChoice:
        return const Color(0xFF0277BD);
      case QuestionType.fillInBlank:
        return const Color(0xFFE65100);
      case QuestionType.essayDefinition:
        return const Color(0xFF6A1B9A);
      case QuestionType.essayExplanation:
        return const Color(0xFFC2185B);
      case QuestionType.mentionTwo:
        return const Color(0xFF00695C);
    }
  }
}
