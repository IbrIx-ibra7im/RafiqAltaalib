enum QuestionType {
  trueFalse,
  multipleChoice,
  fillInBlank,
  essayDefinition,
  essayExplanation,
  mentionTwo,
}

class QuestionItem {
  final String id;
  final String sectionNumber; // e.g. "السؤال الأول - أ"
  final QuestionType type;
  final String prompt;
  final List<String> options; // For MCQs
  final int? correctOptionIndex; // For MCQs (0-indexed)
  final bool? correctBoolAnswer; // For True/False
  final String? fillAnswer; // For fill in blank
  final String modelAnswer; // Detailed text answer
  final String explanation; // Scientific explanation
  final List<String> keyPoints; // Bullet points for easy studying
  final String category; // e.g., "تاريخ التصنيف", "مورفولوجيا وتشريح", "فصائل نباتية"

  const QuestionItem({
    required this.id,
    required this.sectionNumber,
    required this.type,
    required this.prompt,
    this.options = const [],
    this.correctOptionIndex,
    this.correctBoolAnswer,
    this.fillAnswer,
    required this.modelAnswer,
    required this.explanation,
    this.keyPoints = const [],
    required this.category,
  });
}

class ExamSection {
  final String id;
  final String title;
  final String subtitle;
  final String totalMarks;
  final List<QuestionItem> questions;

  const ExamSection({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.totalMarks,
    required this.questions,
  });
}

class FlashcardItem {
  final String id;
  final String frontTitle;
  final String frontCategory;
  final String backTitle;
  final String backDescription;
  final List<String> details;

  const FlashcardItem({
    required this.id,
    required this.frontTitle,
    required this.frontCategory,
    required this.backTitle,
    required this.backDescription,
    this.details = const [],
  });
}

class ExamMetaData {
  final String university;
  final String college;
  final String examSession;
  final String semester;
  final String courseName;
  final String duration;
  final String instructor;

  const ExamMetaData({
    required this.university,
    required this.college,
    required this.examSession,
    required this.semester,
    required this.courseName,
    required this.duration,
    required this.instructor,
  });
}
