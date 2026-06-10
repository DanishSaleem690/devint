import 'package:devinterview_ai/features/auth/presentation/forgot_password_screen.dart';
import 'package:devinterview_ai/features/auth/presentation/login_screen.dart';
import 'package:devinterview_ai/features/auth/presentation/signup_screen.dart';
import 'package:devinterview_ai/features/cv_upload/presentation/cv_upload_screen.dart';
import 'package:devinterview_ai/features/dashboard/presentation/dashboard_screen.dart';
import 'package:devinterview_ai/features/history/presentation/history_screen.dart';
import 'package:devinterview_ai/features/interview/presentation/interview_report_screen.dart';
import 'package:devinterview_ai/features/interview/presentation/mock_interview_screen.dart';
import 'package:devinterview_ai/features/interview/presentation/question_generator_screen.dart';
import 'package:devinterview_ai/features/job_description/presentation/job_description_screen.dart';
import 'package:devinterview_ai/features/match_analysis/presentation/match_analysis_screen.dart';
import 'package:devinterview_ai/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AppRoutes {
  AppRoutes._();

  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const dashboard = '/';
  static const cvUpload = '/cv-upload';
  static const jobDescription = '/job-description';
  static const matchAnalysis = '/match-analysis';
  static const questionGenerator = '/question-generator';
  static const mockInterview = '/mock-interview';
  static const interviewReport = '/interview-report';
  static const history = '/history';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.dashboard,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      if (authState.isLoading) return null;

      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.signup ||
          state.matchedLocation == AppRoutes.forgotPassword;

      if (!isLoggedIn && !isAuthRoute) return AppRoutes.login;
      if (isLoggedIn && isAuthRoute) return AppRoutes.dashboard;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.cvUpload,
        builder: (context, state) => const CvUploadScreen(),
      ),
      GoRoute(
        path: AppRoutes.jobDescription,
        builder: (context, state) => const JobDescriptionScreen(),
      ),
      GoRoute(
        path: AppRoutes.matchAnalysis,
        builder: (context, state) => const MatchAnalysisScreen(),
      ),
      GoRoute(
        path: AppRoutes.questionGenerator,
        builder: (context, state) => const QuestionGeneratorScreen(),
      ),
      GoRoute(
        path: AppRoutes.mockInterview,
        builder: (context, state) => const MockInterviewScreen(),
      ),
      GoRoute(
        path: AppRoutes.interviewReport,
        builder: (context, state) {
          final interviewId = state.uri.queryParameters['id'];
          return InterviewReportScreen(interviewId: interviewId);
        },
      ),
      GoRoute(
        path: AppRoutes.history,
        builder: (context, state) => const HistoryScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.uri}')),
    ),
  );
});
