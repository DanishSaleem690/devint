import 'package:devinterview_ai/core/router/app_router.dart';
import 'package:devinterview_ai/core/theme/app_theme.dart';
import 'package:devinterview_ai/core/widgets/glass_card.dart';
import 'package:devinterview_ai/core/widgets/loading_overlay.dart';
import 'package:devinterview_ai/core/widgets/primary_button.dart';
import 'package:devinterview_ai/models/interview_question_model.dart';
import 'package:devinterview_ai/providers/interview_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MockInterviewScreen extends ConsumerStatefulWidget {
  const MockInterviewScreen({super.key});

  @override
  ConsumerState<MockInterviewScreen> createState() =>
      _MockInterviewScreenState();
}

class _MockInterviewScreenState extends ConsumerState<MockInterviewScreen> {
  final _answerController = TextEditingController();
  bool _isEvaluating = false;
  bool _showFeedback = false;
  InterviewQuestionModel? _evaluatedQuestion;

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _submitAnswer() async {
    if (_answerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please type your answer')),
      );
      return;
    }

    setState(() {
      _isEvaluating = true;
      _showFeedback = false;
    });

    try {
      final evaluated = await ref
          .read(interviewSessionProvider.notifier)
          .evaluateCurrentAnswer(_answerController.text.trim());

      setState(() {
        _evaluatedQuestion = evaluated;
        _showFeedback = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isEvaluating = false);
    }
  }

  Future<void> _nextOrFinish() async {
    final questions = ref.read(interviewQuestionsProvider);
    final index = ref.read(currentQuestionIndexProvider);

    if (index < questions.length - 1) {
      ref.read(interviewSessionProvider.notifier).nextQuestion();
      _answerController.clear();
      setState(() {
        _showFeedback = false;
        _evaluatedQuestion = null;
      });
      return;
    }

    setState(() => _isEvaluating = true);
    try {
      final category = questions.isNotEmpty
          ? questions.first.category
          : 'Mixed';
      final interview = await ref
          .read(interviewSessionProvider.notifier)
          .completeInterview(category);

      if (mounted) {
        context.go('${AppRoutes.interviewReport}?id=${interview.id}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isEvaluating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final questions = ref.watch(interviewQuestionsProvider);
    final index = ref.watch(currentQuestionIndexProvider);

    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mock Interview')),
        body: const Center(child: Text('No questions generated yet')),
      );
    }

    final question = questions[index];
    final progress = (index + 1) / questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${index + 1}/${questions.length}'),
      ),
      body: LoadingOverlay(
        isLoading: _isEvaluating,
        message: _showFeedback ? null : 'AI is evaluating your answer...',
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.shade200,
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 24),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Chip(
                          label: Text(question.category),
                          backgroundColor:
                              AppColors.primaryBlue.withValues(alpha: 0.12),
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          label: Text(question.difficulty),
                          backgroundColor:
                              AppColors.warning.withValues(alpha: 0.12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      question.question,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (!_showFeedback) ...[
                TextField(
                  controller: _answerController,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Your Answer',
                    hintText: 'Type your answer here...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Submit Answer',
                  icon: Icons.send,
                  isLoading: _isEvaluating,
                  onPressed: _submitAnswer,
                ),
              ],
              if (_showFeedback && _evaluatedQuestion != null) ...[
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Score: ${_evaluatedQuestion!.score}/10',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryBlue,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _ScoreRow(
                        label: 'Technical Accuracy',
                        score: _evaluatedQuestion!.technicalAccuracy ?? 0,
                      ),
                      _ScoreRow(
                        label: 'Completeness',
                        score: _evaluatedQuestion!.completeness ?? 0,
                      ),
                      _ScoreRow(
                        label: 'Clarity',
                        score: _evaluatedQuestion!.clarity ?? 0,
                      ),
                      const Divider(height: 24),
                      const Text('Feedback',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(_evaluatedQuestion!.feedback ?? ''),
                      const SizedBox(height: 16),
                      const Text('Improved Answer',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        _evaluatedQuestion!.improvedAnswer ?? '',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: index < questions.length - 1
                      ? 'Next Question'
                      : 'View Report',
                  icon: Icons.arrow_forward,
                  onPressed: _nextOrFinish,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.label, required this.score});

  final String label;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text('$score/10',
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
