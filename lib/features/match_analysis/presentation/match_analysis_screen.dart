import 'package:devinterview_ai/core/theme/app_theme.dart';
import 'package:devinterview_ai/core/widgets/glass_card.dart';
import 'package:devinterview_ai/core/widgets/primary_button.dart';
import 'package:devinterview_ai/core/widgets/score_badge.dart';
import 'package:devinterview_ai/core/widgets/skill_chip.dart';
import 'package:devinterview_ai/providers/interview_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MatchAnalysisScreen extends ConsumerWidget {
  const MatchAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionState = ref.watch(interviewSessionProvider);
    final analysis = ref.watch(matchAnalysisProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Match Analysis')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassCard(
              child: Column(
                children: [
                  const Icon(Icons.compare_arrows,
                      size: 48, color: AppColors.primaryBlue),
                  const SizedBox(height: 12),
                  Text(
                    'CV vs Job Description',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'AI compares your skills against job requirements',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Run Analysis',
                    icon: Icons.auto_awesome,
                    isLoading: sessionState.isLoading,
                    onPressed: sessionState.isLoading
                        ? null
                        : () async {
                            await ref
                                .read(interviewSessionProvider.notifier)
                                .analyzeMatch();
                            if (!context.mounted) return;
                            final state = ref.read(interviewSessionProvider);
                            if (state.hasError) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(state.error.toString())),
                              );
                            }
                          },
                  ),
                ],
              ),
            ),
            if (analysis != null) ...[
              const SizedBox(height: 24),
              Center(child: ScoreBadge(score: analysis.matchPercentage, size: 100)),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Match Score',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 24),
              if (analysis.matchedSkills.isNotEmpty)
                GlassCard(
                  delay: const Duration(milliseconds: 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Matched Skills',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: analysis.matchedSkills
                            .map((s) => SkillChip(label: s))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              if (analysis.missingSkills.isNotEmpty)
                GlassCard(
                  delay: const Duration(milliseconds: 200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Missing Skills',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: analysis.missingSkills
                            .map((s) => SkillChip(label: s, isMissing: true))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              if (analysis.recommendations.isNotEmpty)
                GlassCard(
                  delay: const Duration(milliseconds: 300),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Recommendations',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 12),
                      ...analysis.recommendations.map(
                        (r) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.lightbulb_outline,
                                  size: 18, color: AppColors.warning),
                              const SizedBox(width: 8),
                              Expanded(child: Text(r)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
