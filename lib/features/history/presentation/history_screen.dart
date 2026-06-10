import 'package:devinterview_ai/core/router/app_router.dart';
import 'package:devinterview_ai/core/theme/app_theme.dart';
import 'package:devinterview_ai/core/utils/date_formatter.dart';
import 'package:devinterview_ai/core/widgets/glass_card.dart';
import 'package:devinterview_ai/core/widgets/score_badge.dart';
import 'package:devinterview_ai/providers/interview_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(interviewHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Interview History')),
      body: history.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'No interview sessions yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Complete a mock interview to see your history',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: sessions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final session = sessions[index];
              return GlassCard(
                delay: Duration(milliseconds: index * 50),
                onTap: () => context.push(
                  '${AppRoutes.interviewReport}?id=${session.id}',
                ),
                child: Row(
                  children: [
                    ScoreBadge(score: session.score, size: 56),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session.category,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormatter.formatDateTime(session.createdAt),
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${session.totalQuestions} questions • ${session.correctAnswers} strong',
                            style: TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
