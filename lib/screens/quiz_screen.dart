import 'package:flutter/material.dart';
import '../data/exam_dataset.dart';
import '../models/exam_models.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  // Modes: 0: All interactive (True/False + MCQ + Blanks), 1: True/False, 2: MCQs, 3: Fill in Blanks
  int _selectedModeIndex = 0;
  List<QuestionItem> _activeQuestions = [];
  int _currentIndex = 0;

  // State for current question
  bool? _selectedBool;
  int? _selectedOptionIndex;
  bool _showBlankAnswer = false;
  bool _hasAnswered = false;

  int _score = 0;
  int _streak = 0;
  int _bestStreak = 0;

  final Map<int, bool> _resultsHistory = {}; // question index -> correct?

  @override
  void initState() {
    super.initState();
    _loadQuestionsForMode(0);
  }

  void _loadQuestionsForMode(int mode) {
    setState(() {
      _selectedModeIndex = mode;
      _currentIndex = 0;
      _score = 0;
      _streak = 0;
      _bestStreak = 0;
      _resultsHistory.clear();
      _resetCurrentQuestionState();

      if (mode == 0) {
        // Combined interactive
        _activeQuestions = [
          ...ExamDataset.trueFalseQuestions,
          ...ExamDataset.mcqQuestions,
          ...ExamDataset.fillInBlankQuestions,
        ];
      } else if (mode == 1) {
        _activeQuestions = List.from(ExamDataset.trueFalseQuestions);
      } else if (mode == 2) {
        _activeQuestions = List.from(ExamDataset.mcqQuestions);
      } else {
        _activeQuestions = List.from(ExamDataset.fillInBlankQuestions);
      }
    });
  }

  void _resetCurrentQuestionState() {
    _selectedBool = null;
    _selectedOptionIndex = null;
    _showBlankAnswer = false;
    _hasAnswered = false;
  }

  void _handleBoolAnswer(bool userChoice) {
    if (_hasAnswered) return;
    final currentQ = _activeQuestions[_currentIndex];
    final isCorrect = userChoice == currentQ.correctBoolAnswer;

    setState(() {
      _selectedBool = userChoice;
      _hasAnswered = true;
      _resultsHistory[_currentIndex] = isCorrect;

      if (isCorrect) {
        _score++;
        _streak++;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _streak = 0;
      }
    });
  }

  void _handleOptionSelect(int index) {
    if (_hasAnswered) return;
    final currentQ = _activeQuestions[_currentIndex];
    final isCorrect = index == currentQ.correctOptionIndex;

    setState(() {
      _selectedOptionIndex = index;
      _hasAnswered = true;
      _resultsHistory[_currentIndex] = isCorrect;

      if (isCorrect) {
        _score++;
        _streak++;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _streak = 0;
      }
    });
  }

  void _handleSelfEvaluateBlank(bool userKnewIt) {
    if (_hasAnswered) return;
    setState(() {
      _showBlankAnswer = true;
      _hasAnswered = true;
      _resultsHistory[_currentIndex] = userKnewIt;

      if (userKnewIt) {
        _score++;
        _streak++;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _streak = 0;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _activeQuestions.length - 1) {
      setState(() {
        _currentIndex++;
        _resetCurrentQuestionState();
      });
    } else {
      _showCompletionDialog();
    }
  }

  void _previousQuestion() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _resetCurrentQuestionState();
      });
    }
  }

  void _showCompletionDialog() {
    final percentage = ((_score / _activeQuestions.length) * 100).round();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('نتيجة الاختبار', textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: percentage >= 70 ? Colors.green[100] : Colors.amber[100],
                ),
                child: Center(
                  child: Text(
                    '$percentage%',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: percentage >= 70 ? Colors.green[900] : Colors.orange[900],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'أجبت بشكل صحيح على $_score من أصل ${_activeQuestions.length} سؤال.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                'أعلى سلسلة إجابات متتالية: $_bestStreak 🔥',
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _loadQuestionsForMode(_selectedModeIndex);
              },
              child: const Text('إعادة المحاولة'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('العودة للرئيسية'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_activeQuestions.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final currentQ = _activeQuestions[_currentIndex];
    final progress = (_currentIndex + 1) / _activeQuestions.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الاختبار التفاعلي'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filter modes pill bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.grey[100],
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildModeFilterChip('جميع التفاعلي (${ExamDataset.trueFalseQuestions.length + ExamDataset.mcqQuestions.length + ExamDataset.fillInBlankQuestions.length})', 0),
                  const SizedBox(width: 8),
                  _buildModeFilterChip('صح وخطأ (${ExamDataset.trueFalseQuestions.length})', 1),
                  const SizedBox(width: 8),
                  _buildModeFilterChip('اختيار من متعدد (${ExamDataset.mcqQuestions.length})', 2),
                  const SizedBox(width: 8),
                  _buildModeFilterChip('أكمل الفراغات (${ExamDataset.fillInBlankQuestions.length})', 3),
                ],
              ),
            ),
          ),

          // Progress indicator & Scores
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'سؤال ${_currentIndex + 1} من ${_activeQuestions.length}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    Row(
                      children: [
                        if (_streak > 1) ...[
                          Text('$_streak 🔥', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                          const SizedBox(width: 12),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'النقاط: $_score',
                            style: const TextStyle(
                              color: Color(0xFF1B5E20),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2E7D32)),
                  ),
                ),
              ],
            ),
          ),

          // Question Card & Interaction
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Category tag
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B5E20).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          currentQ.sectionNumber,
                          style: const TextStyle(
                            color: Color(0xFF1B5E20),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        currentQ.category,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Prompt
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      currentQ.prompt,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        height: 1.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Answer Controls based on question type
                  if (currentQ.type == QuestionType.trueFalse)
                    _buildTrueFalseControls(currentQ),

                  if (currentQ.type == QuestionType.multipleChoice)
                    _buildMcqControls(currentQ),

                  if (currentQ.type == QuestionType.fillInBlank)
                    _buildFillInBlankControls(currentQ),

                  // Explanation after answering
                  if (_hasAnswered) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F8E9),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _resultsHistory[_currentIndex] == true
                                    ? Icons.check_circle
                                    : Icons.info_outline,
                                color: _resultsHistory[_currentIndex] == true
                                    ? Colors.green
                                    : Colors.orange[800],
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _resultsHistory[_currentIndex] == true
                                    ? 'إجابة صحيحة! أحسنت'
                                    : 'توضيح الإجابة الصحيحة',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _resultsHistory[_currentIndex] == true
                                      ? Colors.green[900]
                                      : Colors.orange[900],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            currentQ.modelAnswer,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF1B5E20),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            currentQ.explanation,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[800],
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Bottom Navigation Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('السابق'),
                  onPressed: _currentIndex > 0 ? _previousQuestion : null,
                ),
                ElevatedButton.icon(
                  icon: Icon(_currentIndex == _activeQuestions.length - 1
                      ? Icons.done_all
                      : Icons.arrow_forward),
                  label: Text(_currentIndex == _activeQuestions.length - 1
                      ? 'إنهاء الاختبار'
                      : 'السؤال التالي'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onPressed: _hasAnswered ? _nextQuestion : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeFilterChip(String label, int modeIndex) {
    final isSelected = _selectedModeIndex == modeIndex;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => _loadQuestionsForMode(modeIndex),
      selectedColor: const Color(0xFF1B5E20),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
    );
  }

  Widget _buildTrueFalseControls(QuestionItem q) {
    return Row(
      children: [
        Expanded(
          child: _buildChoiceButton(
            label: 'صح ( ✓ )',
            icon: Icons.check,
            isSelected: _selectedBool == true,
            isCorrect: q.correctBoolAnswer == true,
            onPressed: () => _handleBoolAnswer(true),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildChoiceButton(
            label: 'خطأ ( x )',
            icon: Icons.close,
            isSelected: _selectedBool == false,
            isCorrect: q.correctBoolAnswer == false,
            onPressed: () => _handleBoolAnswer(false),
          ),
        ),
      ],
    );
  }

  Widget _buildMcqControls(QuestionItem q) {
    return Column(
      children: List.generate(q.options.length, (index) {
        final opt = q.options[index];
        final isSelected = _selectedOptionIndex == index;
        final isCorrect = q.correctOptionIndex == index;

        Color? btnColor;
        Color textColor = Colors.black87;
        IconData icon = Icons.radio_button_unchecked;

        if (_hasAnswered) {
          if (isCorrect) {
            btnColor = Colors.green[100];
            textColor = Colors.green[900]!;
            icon = Icons.check_circle;
          } else if (isSelected) {
            btnColor = Colors.red[100];
            textColor = Colors.red[900]!;
            icon = Icons.cancel;
          }
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: btnColor ?? Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _hasAnswered ? null : () => _handleOptionSelect(index),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _hasAnswered && isCorrect
                        ? Colors.green
                        : (_hasAnswered && isSelected
                            ? Colors.red
                            : Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(icon, color: textColor, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        opt,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected || isCorrect
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: textColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildFillInBlankControls(QuestionItem q) {
    if (!_showBlankAnswer && !_hasAnswered) {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Colors.amber),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'تذكر الإجابة في ذهنك أولاً، ثم اضغط على زر كشف الإجابة للتحقق من حفظك.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.visibility),
            label: const Text('كشف الإجابة النموذجية'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              setState(() {
                _showBlankAnswer = true;
              });
            },
          ),
        ],
      );
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.green),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'الكلمة أو العبارة المطلوبة:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.green),
              ),
              const SizedBox(height: 6),
              Text(
                q.fillAnswer ?? q.modelAnswer,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
        ),
        if (!_hasAnswered) ...[
          const SizedBox(height: 16),
          const Text('هل كانت إجابتك الذهنية صحيحة؟', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.thumb_up),
                  label: const Text('نعم، كنت أعرفها'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  onPressed: () => _handleSelfEvaluateBlank(true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.thumb_down),
                  label: const Text('لم أكن متأكداً'),
                  onPressed: () => _handleSelfEvaluateBlank(false),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildChoiceButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required bool isCorrect,
    required VoidCallback onPressed,
  }) {
    Color? bgColor = Colors.white;
    Color fgColor = Colors.black87;

    if (_hasAnswered) {
      if (isCorrect) {
        bgColor = Colors.green[100];
        fgColor = Colors.green[900]!;
      } else if (isSelected) {
        bgColor = Colors.red[100];
        fgColor = Colors.red[900]!;
      }
    }

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _hasAnswered ? null : onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hasAnswered && isCorrect
                  ? Colors.green
                  : (_hasAnswered && isSelected ? Colors.red : Colors.grey.shade300),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: fgColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: fgColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
