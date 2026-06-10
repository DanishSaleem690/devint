import 'package:devinterview_ai/core/theme/app_theme.dart';
import 'package:devinterview_ai/core/widgets/glass_card.dart';
import 'package:devinterview_ai/core/widgets/score_badge.dart';
import 'package:devinterview_ai/core/widgets/skill_chip.dart';
import 'package:devinterview_ai/features/ads/banner_ad_widget.dart';
import 'package:devinterview_ai/features/ads/rewarded_ad_service.dart';
import 'package:devinterview_ai/models/interview_model.dart';
import 'package:devinterview_ai/providers/interview_session_provider.dart';
import 'package:devinterview_ai/providers/service_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InterviewReportScreen extends ConsumerStatefulWidget {
  const InterviewReportScreen({super.key, this.interviewId});

  final String? interviewId;

  @override
  ConsumerState<InterviewReportScreen> createState() =>
      _InterviewReportScreenState();
}

class _InterviewReportScreenState extends ConsumerState<InterviewReportScreen> {
  InterviewModel? _interview;
  bool _isLoading = true;
  bool _detailedUnlocked = false;
  final _rewardedAdService = RewardedAdService();

  @override
  void initState() {
    super.initState();
    _rewardedAdService.preload();
    _loadInterview();
  }

  @override
  void dispose() {
    _rewardedAdService.dispose();
    super.dispose();
  }

  Future<void> _loadInterview() async {
    InterviewModel? interview;

    if (widget.interviewId != null) {
      interview = await ref
          .read(interviewRepositoryProvider)
          .getInterview(widget.interviewId!);
    } else {
      interview = ref.read(completedInterviewProvider);
    }

    if (mounted) {
      setState(() {
        _interview = interview;
        _isLoading = false;
      });
    }
  }

  Future<void> _unlockDetailedFeedback() async {
    final rewarded = await _rewardedAdService.showRewardedAd();
    if (rewarded && mounted) {
      setState(() => _detailedUnlocked = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Interview Report')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final interview = _interview;
    if (interview == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Interview Report')),
        body: const Center(child: Text('Report not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Interview Report')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: ScoreBadge(score: interview.score, size: 110)),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Overall Score',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text('${interview.totalQuestions}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const Text('Total Questions'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text('${interview.correctAnswers}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const Text('Strong Answers'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (interview.strongAreas.isNotEmpty)
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Strong Areas',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: interview.strongAreas
                          .map((s) => SkillChip(label: s))
                          .toList(),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            if (interview.weakAreas.isNotEmpty)
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Weak Areas',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: interview.weakAreas
                          .map((s) => SkillChip(label: s, isMissing: true))
                          .toList(),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Summary',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(interview.feedback),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (!_detailedUnlocked)
              GlassCard(
                child: Column(
                  children: [
                    const Icon(Icons.lock_outline, color: AppColors.warning),
                    const SizedBox(height: 8),
                    const Text('Watch ad for detailed per-question feedback'),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _unlockDetailedFeedback,
                      icon: const Icon(Icons.ondemand_video),
                      label: const Text('Unlock Detailed Report'),
                    ),
                  ],
                ),
              ),
            if (_detailedUnlocked) ...[
              Text(
                'Question Breakdown',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              ...interview.questions.asMap().entries.map((entry) {
                final i = entry.key;
                final q = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Q${i + 1}: ${q.question}',
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text('Score: ${q.score ?? 0}/10'),
                        if (q.feedback != null) ...[
                          const SizedBox(height: 4),
                          Text(q.feedback!,
                              style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 24),
            const Center(child: BannerAdWidget()),
          ],
        ),
      ),
    );
  }
}
