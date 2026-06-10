import 'package:devinterview_ai/core/router/app_router.dart';
import 'package:devinterview_ai/core/theme/app_theme.dart';
import 'package:devinterview_ai/core/theme/theme_provider.dart';
import 'package:devinterview_ai/core/utils/date_formatter.dart';
import 'package:devinterview_ai/core/widgets/glass_card.dart';
import 'package:devinterview_ai/features/ads/banner_ad_widget.dart';
import 'package:devinterview_ai/providers/auth_provider.dart';
import 'package:devinterview_ai/providers/dashboard_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final stats = ref.watch(dashboardStatsProvider);
    final resume = ref.watch(latestResumeProvider);
    final job = ref.watch(latestJobProvider);

    final userName = profile.valueOrNull?.name ?? 'Developer';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push(AppRoutes.history),
          ),
          IconButton(
            icon: Icon(
              ref.watch(themeModeProvider) == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassCard(
                delay: const Duration(milliseconds: 0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.15),
                      child: Text(
                        userName.isNotEmpty ? userName[0].toUpperCase() : 'D',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, $userName',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ready to practice today?',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              stats.when(
                data: (data) => Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Sessions',
                        value: '${data.totalSessions}',
                        icon: Icons.quiz_outlined,
                        delay: const Duration(milliseconds: 100),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Avg Score',
                        value: '${data.averageScore}%',
                        icon: Icons.trending_up,
                        delay: const Duration(milliseconds: 200),
                      ),
                    ),
                  ],
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 12),
              stats.when(
                data: (data) => GlassCard(
                  delay: const Duration(milliseconds: 300),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          color: AppColors.primaryBlue),
                      const SizedBox(width: 12),
                      Text(
                        data.lastPracticeDate != null
                            ? 'Last practice: ${DateFormatter.formatDate(data.lastPracticeDate!)}'
                            : 'No practice sessions yet',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 24),
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              _ActionCard(
                title: 'Upload CV',
                subtitle: resume.valueOrNull != null
                    ? 'CV uploaded • ${resume.valueOrNull!.level}'
                    : 'Upload your resume (PDF/DOCX)',
                icon: Icons.description_outlined,
                color: AppColors.primaryBlue,
                onTap: () => context.push(AppRoutes.cvUpload),
                delay: const Duration(milliseconds: 400),
              ),
              const SizedBox(height: 12),
              _ActionCard(
                title: 'Upload Job Description',
                subtitle: job.valueOrNull != null
                    ? 'JD saved • ${job.valueOrNull!.requiredSkills.length} skills'
                    : 'Paste or upload job description',
                icon: Icons.work_outline,
                color: AppColors.accentBlue,
                onTap: () => context.push(AppRoutes.jobDescription),
                delay: const Duration(milliseconds: 500),
              ),
              const SizedBox(height: 12),
              _ActionCard(
                title: 'Match Analysis',
                subtitle: 'Compare CV vs Job Description',
                icon: Icons.compare_arrows,
                color: AppColors.success,
                onTap: () => context.push(AppRoutes.matchAnalysis),
                delay: const Duration(milliseconds: 600),
              ),
              const SizedBox(height: 12),
              _ActionCard(
                title: 'Start Interview',
                subtitle: 'Generate & practice 10 questions',
                icon: Icons.play_circle_outline,
                color: AppColors.warning,
                onTap: () => context.push(AppRoutes.questionGenerator),
                delay: const Duration(milliseconds: 700),
              ),
              const SizedBox(height: 24),
              const Center(child: BannerAdWidget()),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.delay,
  });

  final String label;
  final String value;
  final IconData icon;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      delay: delay,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primaryBlue),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    required this.delay,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      delay: delay,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
