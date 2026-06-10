import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devinterview_ai/models/interview_question_model.dart';

class InterviewModel {
  const InterviewModel({
    required this.id,
    required this.uid,
    required this.score,
    required this.questions,
    required this.feedback,
    required this.strongAreas,
    required this.weakAreas,
    required this.createdAt,
    this.category = 'Mixed',
  });

  final String id;
  final String uid;
  final int score;
  final List<InterviewQuestionModel> questions;
  final String feedback;
  final List<String> strongAreas;
  final List<String> weakAreas;
  final DateTime createdAt;
  final String category;

  int get totalQuestions => questions.length;

  int get correctAnswers =>
      questions.where((q) => (q.score ?? 0) >= 7).length;

  factory InterviewModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final questionsList = (data['questions'] as List<dynamic>? ?? [])
        .map((q) => InterviewQuestionModel.fromJson(
              Map<String, dynamic>.from(q as Map),
            ))
        .toList();

    return InterviewModel(
      id: doc.id,
      uid: data['uid'] as String? ?? '',
      score: data['score'] as int? ?? 0,
      questions: questionsList,
      feedback: data['feedback'] as String? ?? '',
      strongAreas: List<String>.from(data['strongAreas'] ?? []),
      weakAreas: List<String>.from(data['weakAreas'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      category: data['category'] as String? ?? 'Mixed',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'score': score,
      'questions': questions.map((q) => q.toJson()).toList(),
      'feedback': feedback,
      'strongAreas': strongAreas,
      'weakAreas': weakAreas,
      'createdAt': Timestamp.fromDate(createdAt),
      'category': category,
    };
  }
}
