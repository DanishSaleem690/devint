import 'package:devinterview_ai/models/job_description_model.dart';
import 'package:devinterview_ai/models/resume_model.dart';
import 'package:devinterview_ai/providers/auth_provider.dart';
import 'package:devinterview_ai/providers/service_providers.dart';
import 'package:devinterview_ai/services/firebase/firestore_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return const DashboardStats(
      totalSessions: 0,
      averageScore: 0,
      lastPracticeDate: null,
    );
  }
  return ref.read(interviewRepositoryProvider).getDashboardStats(user.uid);
});

final latestResumeProvider = StreamProvider<ResumeModel?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  return ref.watch(resumeRepositoryProvider).watchLatest(user.uid);
});

final latestJobProvider = StreamProvider<JobDescriptionModel?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  return ref.watch(jobDescriptionRepositoryProvider).watchLatest(user.uid);
});
