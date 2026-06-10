import 'package:devinterview_ai/core/constants/app_constants.dart';
import 'package:devinterview_ai/core/router/app_router.dart';
import 'package:devinterview_ai/core/theme/app_theme.dart';
import 'package:devinterview_ai/core/widgets/glass_card.dart';
import 'package:devinterview_ai/core/widgets/primary_button.dart';
import 'package:devinterview_ai/features/ads/rewarded_ad_service.dart';
import 'package:devinterview_ai/providers/interview_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class QuestionGeneratorScreen extends ConsumerStatefulWidget {
  const QuestionGeneratorScreen({super.key});

  @override
  ConsumerState<QuestionGeneratorScreen> createState() =>
      _QuestionGeneratorScreenState();
}

class _QuestionGeneratorScreenState
    extends ConsumerState<QuestionGeneratorScreen> {
  String _difficulty = 'Medium';
  final Set<String> _selectedCategories = {'Angular', 'TypeScript'};
  final _rewardedAdService = RewardedAdService();
  bool _sessionUnlocked = false;

  @override
  void initState() {
    super.initState();
    _rewardedAdService.preload();
  }

  @override
  void dispose() {
    _rewardedAdService.dispose();
    super.dispose();
  }

  Future<void> _unlockSession() async {
    final rewarded = await _rewardedAdService.showRewardedAd();
    if (rewarded && mounted) {
      setState(() => _sessionUnlocked = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Extra session unlocked!')),
      );
    }
  }

  Future<void> _generate() async {
    await ref.read(interviewSessionProvider.notifier).generateQuestions(
          difficulty: _difficulty,
          categories: _selectedCategories.toList(),
        );

    final state = ref.read(interviewSessionProvider);
    if (state.hasError && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
      return;
    }

    if (mounted) context.push(AppRoutes.mockInterview);
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(interviewSessionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Start Interview')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Configure Session',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${AppConstants.questionsPerSession} personalized questions',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),
                  const Text('Difficulty',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: AppConstants.difficultyLevels
                        .map((d) => ButtonSegment(value: d, label: Text(d)))
                        .toList(),
                    selected: {_difficulty},
                    onSelectionChanged: (s) =>
                        setState(() => _difficulty = s.first),
                  ),
                  const SizedBox(height: 24),
                  const Text('Categories',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.questionCategories.map((cat) {
                      final selected = _selectedCategories.contains(cat);
                      return FilterChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedCategories.add(cat);
                            } else {
                              _selectedCategories.remove(cat);
                            }
                          });
                        },
                        selectedColor:
                            AppColors.primaryBlue.withValues(alpha: 0.2),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (!_sessionUnlocked)
              GlassCard(
                child: Column(
                  children: [
                    const Icon(Icons.play_circle_outline,
                        size: 40, color: AppColors.warning),
                    const SizedBox(height: 8),
                    const Text('Watch an ad to unlock extra session'),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: 'Watch Ad to Unlock',
                      icon: Icons.ondemand_video,
                      isOutlined: true,
                      onPressed: _unlockSession,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Generate Questions',
              icon: Icons.auto_awesome,
              isLoading: sessionState.isLoading,
              onPressed: sessionState.isLoading || _selectedCategories.isEmpty
                  ? null
                  : _generate,
            ),
          ],
        ),
      ),
    );
  }
}
