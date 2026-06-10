class InterviewQuestionModel {
  const InterviewQuestionModel({
    required this.question,
    required this.category,
    required this.difficulty,
    this.userAnswer,
    this.score,
    this.feedback,
    this.improvedAnswer,
    this.technicalAccuracy,
    this.completeness,
    this.clarity,
  });

  final String question;
  final String category;
  final String difficulty;
  final String? userAnswer;
  final int? score;
  final String? feedback;
  final String? improvedAnswer;
  final int? technicalAccuracy;
  final int? completeness;
  final int? clarity;

  factory InterviewQuestionModel.fromJson(Map<String, dynamic> json) {
    return InterviewQuestionModel(
      question: json['question'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      difficulty: json['difficulty'] as String? ?? 'Medium',
      userAnswer: json['userAnswer'] as String?,
      score: json['score'] as int?,
      feedback: json['feedback'] as String?,
      improvedAnswer: json['improvedAnswer'] as String?,
      technicalAccuracy: json['technicalAccuracy'] as int?,
      completeness: json['completeness'] as int?,
      clarity: json['clarity'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'category': category,
      'difficulty': difficulty,
      if (userAnswer != null) 'userAnswer': userAnswer,
      if (score != null) 'score': score,
      if (feedback != null) 'feedback': feedback,
      if (improvedAnswer != null) 'improvedAnswer': improvedAnswer,
      if (technicalAccuracy != null) 'technicalAccuracy': technicalAccuracy,
      if (completeness != null) 'completeness': completeness,
      if (clarity != null) 'clarity': clarity,
    };
  }

  InterviewQuestionModel copyWith({
    String? userAnswer,
    int? score,
    String? feedback,
    String? improvedAnswer,
    int? technicalAccuracy,
    int? completeness,
    int? clarity,
  }) {
    return InterviewQuestionModel(
      question: question,
      category: category,
      difficulty: difficulty,
      userAnswer: userAnswer ?? this.userAnswer,
      score: score ?? this.score,
      feedback: feedback ?? this.feedback,
      improvedAnswer: improvedAnswer ?? this.improvedAnswer,
      technicalAccuracy: technicalAccuracy ?? this.technicalAccuracy,
      completeness: completeness ?? this.completeness,
      clarity: clarity ?? this.clarity,
    );
  }
}
