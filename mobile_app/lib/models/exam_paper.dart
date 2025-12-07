class Submission {
  final String studentId;
  final String questionId;
  final String questionType; // 'a', 'b', 'c', 'd'
  final String questionText;
  final String studentAnswer;
  final int maxMarks;

  Submission({
    required this.studentId,
    required this.questionId,
    required this.questionType,
    required this.questionText,
    required this.studentAnswer,
    required this.maxMarks,
  });

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'question_id': questionId,
      'question_type': questionType,
      'question_text': questionText,
      'student_answer': studentAnswer,
      'max_marks': maxMarks,
    };
  }
}

class GradeResponse {
  final String questionId;
  final int awardedMarks;
  final int maxMarks;
  final String feedback;
  final bool missingSowa;
  final int? level;

  GradeResponse({
    required this.questionId,
    required this.awardedMarks,
    required this.maxMarks,
    required this.feedback,
    required this.missingSowa,
    this.level,
  });

  factory GradeResponse.fromJson(Map<String, dynamic> json) {
    return GradeResponse(
      questionId: json['question_id'],
      awardedMarks: json['awarded_marks'],
      maxMarks: json['max_marks'],
      feedback: json['feedback'],
      missingSowa: json['missing_sowa'] ?? false,
      level: json['level'],
    );
  }
}
