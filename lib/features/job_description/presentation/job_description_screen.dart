import 'package:devinterview_ai/core/utils/validators.dart';
import 'package:devinterview_ai/core/widgets/custom_text_field.dart';
import 'package:devinterview_ai/core/widgets/glass_card.dart';
import 'package:devinterview_ai/core/widgets/loading_overlay.dart';
import 'package:devinterview_ai/core/widgets/primary_button.dart';
import 'package:devinterview_ai/core/widgets/skill_chip.dart';
import 'package:devinterview_ai/providers/auth_provider.dart';
import 'package:devinterview_ai/providers/dashboard_provider.dart';
import 'package:devinterview_ai/providers/service_providers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class JobDescriptionScreen extends ConsumerStatefulWidget {
  const JobDescriptionScreen({super.key});

  @override
  ConsumerState<JobDescriptionScreen> createState() =>
      _JobDescriptionScreenState();
}

class _JobDescriptionScreenState extends ConsumerState<JobDescriptionScreen> {
  final _contentController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _saveFromText() async {
    if (Validators.required(_contentController.text, field: 'Job description') !=
        null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a job description')),
      );
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(jobDescriptionRepositoryProvider).saveFromText(
            uid: user.uid,
            content: _contentController.text,
          );
      ref.invalidate(latestJobProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job description saved!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _uploadPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(jobDescriptionRepositoryProvider).saveFromPdf(
            uid: user.uid,
            fileBytes: file.bytes!,
            fileName: file.name,
          );
      ref.invalidate(latestJobProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job description extracted from PDF!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = ref.watch(latestJobProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Job Description')),
      body: LoadingOverlay(
        isLoading: _isLoading,
        message: 'Analyzing job description...',
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      controller: _contentController,
                      label: 'Paste Job Description',
                      hint: 'Paste the full job description here...',
                      maxLines: 8,
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'Save & Analyze',
                      icon: Icons.analytics_outlined,
                      isLoading: _isLoading,
                      onPressed: _saveFromText,
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: 'Upload PDF',
                      icon: Icons.picture_as_pdf,
                      isOutlined: true,
                      isLoading: _isLoading,
                      onPressed: _uploadPdf,
                    ),
                  ],
                ),
              ),
              job.when(
                data: (data) {
                  if (data == null) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      Text(
                        'Extracted Requirements',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _InfoRow(
                              label: 'Experience',
                              value: data.experienceRequirement,
                            ),
                            const SizedBox(height: 12),
                            const Text('Required Skills',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: data.requiredSkills
                                  .map((s) => SkillChip(label: s))
                                  .toList(),
                            ),
                            if (data.responsibilities.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              const Text('Responsibilities',
                                  style: TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              ...data.responsibilities.map(
                                (r) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('• '),
                                      Expanded(child: Text(r)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child:
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        Expanded(child: Text(value)),
      ],
    );
  }
}
