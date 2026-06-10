import 'package:devinterview_ai/models/interview_model.dart';
import 'package:devinterview_ai/models/interview_question_model.dart';
import 'package:devinterview_ai/models/match_analysis_model.dart';
import 'package:devinterview_ai/providers/auth_provider.dart';
import 'package:devinterview_ai/providers/dashboard_provider.dart';
import 'package:devinterview_ai/providers/service_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final matchAnalysisProvider =
    StateProvider<MatchAnalysisModel?>((ref) => null);

final interviewQuestionsProvider =
    StateProvider<List<InterviewQuestionModel>>((ref) => []);

final currentQuestionIndexProvider = StateProvider<int>((ref) => 0);

final completedInterviewProvider =
    StateProvider<InterviewModel?>((ref) => null);

final interviewHistoryProvider = StreamProvider<List<InterviewModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.watch(interviewRepositoryProvider).watchInterviews(user.uid);
});

class InterviewSessionController extends StateNotifier<AsyncValue<void>> {
  InterviewSessionController(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  Future<void> analyzeMatch() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final resume = await _ref.read(latestResumeProvider.future);
      final job = await _ref.read(latestJobProvider.future);

      if (resume == null || job == null) {
        throw Exception('Upload both CV and Job Description first.');
      }

      final analysis = await _ref.read(interviewRepositoryProvider).analyzeMatch(
            cvSkills: [...resume.skills, ...resume.technologies],
            cvExperience: resume.experience,
            cvLevel: resume.level,
            jobSkills: job.requiredSkills,
            jobExperience: job.experienceRequirement,
          );

      _ref.read(matchAnalysisProvider.notifier).state = analysis;
    });
  }

  Future<void> generateQuestions({
    required String difficulty,
    required List<String> categories,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final resume = await _ref.read(latestResumeProvider.future);
      final job = await _ref.read(latestJobProvider.future);

      if (resume == null || job == null) {
        throw Exception('Upload both CV and Job Description first.');
      }

      final questions =
          await _ref.read(interviewRepositoryProvider).generateQuestions(
                cvSkills: [...resume.skills, ...resume.technologies],
                jobSkills: job.requiredSkills,
                difficulty: difficulty,
                categories: categories,
              );

      _ref.read(interviewQuestionsProvider.notifier).state = questions;
      _ref.read(currentQuestionIndexProvider.notifier).state = 0;
    });
  }

  Future<InterviewQuestionModel> evaluateCurrentAnswer(String answer) async {
    final questions = _ref.read(interviewQuestionsProvider);
    final index = _ref.read(currentQuestionIndexProvider);
    final question = questions[index];

    final evaluated = await _ref.read(interviewRepositoryProvider).evaluateAnswer(
          question: question,
          userAnswer: answer,
        );

    final updated = List<InterviewQuestionModel>.from(questions);
    updated[index] = evaluated;
    _ref.read(interviewQuestionsProvider.notifier).state = updated;

    return evaluated;
  }

  void nextQuestion() {
    final index = _ref.read(currentQuestionIndexProvider);
    final total = _ref.read(interviewQuestionsProvider).length;
    if (index < total - 1) {
      _ref.read(currentQuestionIndexProvider.notifier).state = index + 1;
    }
  }

  Future<InterviewModel> completeInterview(String category) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) throw Exception('Not authenticated');

    final questions = _ref.read(interviewQuestionsProvider);
    final interview = await _ref.read(interviewRepositoryProvider).saveInterview(
          uid: user.uid,
          questions: questions,
          category: category,
        );

    _ref.read(completedInterviewProvider.notifier).state = interview;
    return interview;
  }

  void resetSession() {
    _ref.read(interviewQuestionsProvider.notifier).state = [];
    _ref.read(currentQuestionIndexProvider.notifier).state = 0;
    _ref.read(completedInterviewProvider.notifier).state = null;
  }
}

final interviewSessionProvider =
    StateNotifierProvider<InterviewSessionController, AsyncValue<void>>((ref) {
  return InterviewSessionController(ref);
});
