import 'package:devinterview_ai/core/theme/app_theme.dart';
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

class CvUploadScreen extends ConsumerStatefulWidget {
  const CvUploadScreen({super.key});

  @override
  ConsumerState<CvUploadScreen> createState() => _CvUploadScreenState();
}

class _CvUploadScreenState extends ConsumerState<CvUploadScreen> {
  bool _isLoading = false;
  String? _selectedFileName;

  Future<void> _pickAndUpload() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'doc'],
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    if (file.bytes == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not read file. Try again.')),
        );
      }
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() {
      _isLoading = true;
      _selectedFileName = file.name;
    });

    try {
      await ref.read(resumeRepositoryProvider).uploadAndAnalyze(
            uid: user.uid,
            fileName: file.name,
            fileBytes: file.bytes!,
          );

      ref.invalidate(latestResumeProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CV uploaded and analyzed successfully!')),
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
    final resume = ref.watch(latestResumeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Upload CV')),
      body: LoadingOverlay(
        isLoading: _isLoading,
        message: 'Analyzing your resume with AI...',
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlassCard(
                child: Column(
                  children: [
                    Icon(Icons.cloud_upload_outlined,
                        size: 64, color: AppColors.primaryBlue.withValues(alpha: 0.7)),
                    const SizedBox(height: 16),
                    Text(
                      'Upload your resume',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Supported formats: PDF, DOCX\nProcessed locally — no cloud storage needed',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    if (_selectedFileName != null) ...[
                      const SizedBox(height: 12),
                      Text(_selectedFileName!, style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Select File',
                      icon: Icons.folder_open,
                      onPressed: _isLoading ? null : _pickAndUpload,
                    ),
                  ],
                ),
              ),
              resume.when(
                data: (data) {
                  if (data == null) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      Text(
                        'Extracted Data',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _InfoRow(label: 'Level', value: data.level),
                            _InfoRow(label: 'Experience', value: data.experience),
                            _InfoRow(label: 'Education', value: data.education),
                            const SizedBox(height: 12),
                            const Text('Skills',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: data.skills
                                  .map((s) => SkillChip(label: s))
                                  .toList(),
                            ),
                            if (data.technologies.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              const Text('Technologies',
                                  style: TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: data.technologies
                                    .map((s) => SkillChip(label: s))
                                    .toList(),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
