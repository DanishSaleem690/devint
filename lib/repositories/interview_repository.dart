import 'package:devinterview_ai/models/interview_model.dart';
import 'package:devinterview_ai/models/interview_question_model.dart';
import 'package:devinterview_ai/models/match_analysis_model.dart';
import 'package:devinterview_ai/services/ai/ai_service.dart';
import 'package:devinterview_ai/services/firebase/firestore_service.dart';

class InterviewRepository {
  InterviewRepository({
    FirestoreService? firestoreService,
    AiService? aiService,
  })  : _firestoreService = firestoreService ?? FirestoreService(),
        _aiService = aiService ?? AiService();

  final FirestoreService _firestoreService;
  final AiService _aiService;

  Future<MatchAnalysisModel> analyzeMatch({
    required List<String> cvSkills,
    required String cvExperience,
    required String cvLevel,
    required List<String> jobSkills,
    required String jobExperience,
  }) {
    return _aiService.analyzeMatch(
      cvSkills: cvSkills,
      cvExperience: cvExperience,
      cvLevel: cvLevel,
      jobSkills: jobSkills,
      jobExperience: jobExperience,
    );
  }

  Future<List<InterviewQuestionModel>> generateQuestions({
    required List<String> cvSkills,
    required List<String> jobSkills,
    required String difficulty,
    required List<String> categories,
  }) {
    return _aiService.generateQuestions(
      cvSkills: cvSkills,
      jobSkills: jobSkills,
      difficulty: difficulty,
      categories: categories,
    );
  }

  Future<InterviewQuestionModel> evaluateAnswer({
    required InterviewQuestionModel question,
    required String userAnswer,
  }) {
    return _aiService.evaluateAnswer(
      question: question,
      userAnswer: userAnswer,
    );
  }

  Future<InterviewModel> saveInterview({
    required String uid,
    required List<InterviewQuestionModel> questions,
    required String category,
  }) async {
    final report = await _aiService.generateInterviewReport(
      questions: questions,
    );

    final interview = InterviewModel(
      id: '',
      uid: uid,
      score: report['overallScore'] as int? ?? 0,
      questions: questions,
      feedback: report['feedback'] as String? ?? '',
      strongAreas: List<String>.from(report['strongAreas'] ?? []),
      weakAreas: List<String>.from(report['weakAreas'] ?? []),
      createdAt: DateTime.now(),
      category: category,
    );

    final id = await _firestoreService.saveInterview(interview);
    return InterviewModel(
      id: id,
      uid: interview.uid,
      score: interview.score,
      questions: interview.questions,
      feedback: interview.feedback,
      strongAreas: interview.strongAreas,
      weakAreas: interview.weakAreas,
      createdAt: interview.createdAt,
      category: interview.category,
    );
  }

  Future<InterviewModel?> getInterview(String id) {
    return _firestoreService.getInterview(id);
  }

  Stream<List<InterviewModel>> watchInterviews(String uid) {
    return _firestoreService.watchInterviews(uid);
  }

  Future<DashboardStats> getDashboardStats(String uid) {
    return _firestoreService.getDashboardStats(uid);
  }
}
