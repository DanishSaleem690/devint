import 'package:devinterview_ai/repositories/auth_repository.dart';
import 'package:devinterview_ai/repositories/interview_repository.dart';
import 'package:devinterview_ai/repositories/job_description_repository.dart';
import 'package:devinterview_ai/repositories/resume_repository.dart';
import 'package:devinterview_ai/services/ai/ai_service.dart';
import 'package:devinterview_ai/services/firebase/auth_service.dart';
import 'package:devinterview_ai/services/firebase/firestore_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final firestoreServiceProvider =
    Provider<FirestoreService>((ref) => FirestoreService());
final aiServiceProvider = Provider<AiService>((ref) => AiService());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    authService: ref.watch(authServiceProvider),
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final resumeRepositoryProvider = Provider<ResumeRepository>((ref) {
  return ResumeRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
    aiService: ref.watch(aiServiceProvider),
  );
});

final jobDescriptionRepositoryProvider =
    Provider<JobDescriptionRepository>((ref) {
  return JobDescriptionRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
    aiService: ref.watch(aiServiceProvider),
  );
});

final interviewRepositoryProvider = Provider<InterviewRepository>((ref) {
  return InterviewRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
    aiService: ref.watch(aiServiceProvider),
  );
});
