import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/tutor.dart';
import '../models/tutor_selection.dart';
import '../routes/app_routes.dart';
import '../services/external_url_launcher.dart';
import '../services/mentora_service.dart';
import '../utils/form_validators.dart';
import '../utils/responsive.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/delete_tutor_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/loading_state_view.dart';
import '../widgets/mentora_card.dart';
import '../widgets/save_selection_dialog.dart';
import '../widgets/section_header.dart';
import '../widgets/unavailable_banner.dart';
import 'edit_tutor_screen.dart';

/// Detailed profile screen displaying tutor info, subject, description, and an editable video URL.
class TutorProfileScreen extends StatefulWidget {
  /// Creates a [TutorProfileScreen] for [tutor].
  const TutorProfileScreen({
    super.key,
    required this.tutor,
    this.service,
    this.urlLauncher,
  });

  /// Initial tutor profile to display.
  final Tutor tutor;

  /// Optional shared service for persisting video URL updates.
  final MentoraService? service;

  /// Optional launcher used to open valid video URLs externally.
  final ExternalUrlLauncher? urlLauncher;

  @override
  State<TutorProfileScreen> createState() => _TutorProfileScreenState();
}

class _TutorProfileScreenState extends State<TutorProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _videoUrlController;
  late final ExternalUrlLauncher _urlLauncher;
  bool _isDeleted = false;

  @override
  void initState() {
    super.initState();
    _urlLauncher = widget.urlLauncher ?? const ExternalUrlLauncher();
    final current = _resolveTutor();
    _videoUrlController = TextEditingController(text: current.videoUrl);
  }

  Tutor _resolveTutor() =>
      widget.service?.findTutorById(widget.tutor.id) ?? widget.tutor;

  @override
  void dispose() {
    _videoUrlController.dispose();
    super.dispose();
  }

  void _saveVideoUrl() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final trimmed = _videoUrlController.text.trim();
    widget.service?.updateTutorVideoUrl(widget.tutor.id, trimmed);
    _videoUrlController.text = trimmed;

    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          trimmed.isEmpty ? 'Video URL deleted' : 'Video URL saved',
        ),
      ),
    );
  }

  Future<void> _pasteVideoUrl() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final pasted = data?.text?.trim() ?? '';
      if (!mounted) return;
      if (pasted.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Clipboard is empty')),
        );
        return;
      }
      _videoUrlController.text = pasted;
      _formKey.currentState?.validate();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to read from clipboard.')),
      );
    }
  }

  void _deleteVideoUrl() {
    _videoUrlController.clear();
    widget.service?.updateTutorVideoUrl(widget.tutor.id, '');
    _formKey.currentState?.validate();
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Video URL deleted')),
    );
  }

  Future<void> _openVideoExternally() async {
    final raw = _videoUrlController.text.trim();
    final validationError = FormValidators.validateVideoUrl(
      raw,
      allowEmpty: false,
    );
    if (validationError != null) {
      _formKey.currentState?.validate();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validationError)),
      );
      return;
    }

    try {
      final launched = await _urlLauncher.openExternalUrl(raw);
      if (!mounted || launched) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open video URL externally')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open video URL externally')),
      );
    }
  }

  Future<void> _openEditScreen(Tutor currentTutor) async {
    await Navigator.of(context).push(
      AppRoutes.smoothRoute<Tutor>(
        EditTutorScreen(tutor: currentTutor, service: widget.service),
      ),
    );
    if (!mounted) return;
    final latest = _resolveTutor();
    if (_videoUrlController.text != latest.videoUrl) {
      _videoUrlController.text = latest.videoUrl;
    }
  }

  Future<void> _confirmDelete(Tutor tutor) async {
    final confirmed = await showDeleteTutorDialog(
      context,
      tutorName: tutor.name,
    );
    if (!confirmed || !mounted) return;
    _isDeleted = true;
    widget.service?.deleteTutor(tutor.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${tutor.name} deleted')),
    );
    Navigator.of(context).pop();
  }

  Future<void> _saveSelection(
    Tutor tutor,
    TutorSelection? existingSelection,
  ) async {
    final note = await showSaveSelectionDialog(
      context,
      tutorName: tutor.name,
      initialNote: existingSelection?.decisionNote ?? '',
    );
    if (note == null || !mounted) return;
    widget.service?.saveTutorSelection(tutor, decisionNote: note);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${tutor.name} saved to My Records')),
    );
  }

  void _removeSelection(Tutor tutor) {
    widget.service?.removeTutorSelection(tutor.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${tutor.name} removed from saved selections')),
    );
  }

  Widget _buildHeaderCard(BuildContext context, Tutor tutor) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return MentoraCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 290;
          final avatar = CircleAvatar(
            radius: isCompact ? 24 : 30,
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: Text(
              tutor.initials,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
          );
          final infoColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tutor.name, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      tutor.subject,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSecondaryContainer,
                      ),
                    ),
                  ),
                  if (tutor.experienceYears > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '${tutor.experienceYears} yrs experience',
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                tutor.isAvailable
                    ? 'Available for mentoring'
                    : 'Currently unavailable',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tutor.isAvailable
                      ? colors.secondary
                      : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                avatar,
                const SizedBox(height: 12),
                infoColumn,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              avatar,
              const SizedBox(width: 16),
              Expanded(child: infoColumn),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDetailsCard(BuildContext context, Tutor tutor) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return MentoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Tutor Information',
            icon: Icons.info_outline_rounded,
          ),
          const SizedBox(height: 12),
          Text('Subject', style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(tutor.subject, style: theme.textTheme.titleMedium),
          const SizedBox(height: 14),
          Text('Description', style: theme.textTheme.labelMedium),
          const SizedBox(height: 6),
          if (tutor.description.trim().isEmpty)
            const UnavailableBanner(
              icon: Icons.description_outlined,
              message: 'No tutor description has been added yet.',
            )
          else
            Text(
              tutor.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVideoCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return MentoraCard(
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Lesson Video URL',
              subtitle: 'Edit, paste, delete, save, or open the video link',
              icon: Icons.ondemand_video_outlined,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _videoUrlController,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: 'Video URL',
                hintText: 'https://www.youtube.com/watch?v=...',
                prefixIcon: Icon(
                  Icons.ondemand_video_outlined,
                  color: colors.primary,
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Paste video URL',
                      onPressed: _pasteVideoUrl,
                      icon: const Icon(Icons.content_paste_rounded),
                    ),
                    IconButton(
                      tooltip: 'Clear video URL',
                      onPressed: () => _videoUrlController.clear(),
                      icon: const Icon(Icons.clear_rounded),
                    ),
                  ],
                ),
              ),
              validator: FormValidators.validateVideoUrl,
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saveVideoUrl,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Video URL'),
              ),
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _videoUrlController,
              builder: (context, value, child) {
                final hasValidUrl =
                    FormValidators.parseValidHttpUri(value.text) != null;
                final hasAnyText = value.text.trim().isNotEmpty;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!hasAnyText) ...[
                      const UnavailableBanner(
                        icon: Icons.videocam_off_outlined,
                        message:
                            'No lesson video URL added yet. Enter or paste an http:// or https:// link above.',
                      ),
                      const SizedBox(height: 10),
                    ],
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final stackButtons =
                            constraints.maxWidth < 300 ||
                            MediaQuery.textScalerOf(context).scale(1) >= 1.25;
                        final deleteButton = OutlinedButton.icon(
                          onPressed: hasAnyText ? _deleteVideoUrl : null,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Delete URL'),
                        );
                        final openButton = FilledButton.tonalIcon(
                          onPressed:
                              hasValidUrl ? _openVideoExternally : null,
                          icon: const Icon(Icons.open_in_new_rounded),
                          label: const Text('Open External'),
                        );

                        if (stackButtons) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              deleteButton,
                              const SizedBox(height: 8),
                              openButton,
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(child: deleteButton),
                            const SizedBox(width: 10),
                            Expanded(child: openButton),
                          ],
                        );
                      },
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Valid http:// or https:// links open in an external browser or video app.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionCard(BuildContext context, Tutor tutor) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selection = widget.service?.selectionForTutor(tutor.id);
    final isSelected = selection != null;

    return MentoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Decision Selection',
            subtitle: isSelected
                ? 'Saved to My Records for comparison'
                : 'Save this tutor to review when deciding',
            trailing: Icon(
              isSelected
                  ? Icons.bookmark_added_rounded
                  : Icons.bookmark_border_rounded,
              color: isSelected ? colors.primary : colors.onSurfaceVariant,
            ),
          ),
          if (isSelected && selection.decisionNote.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                selection.decisionNote,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final stackButtons =
                  isSelected &&
                  (constraints.maxWidth < 300 ||
                      MediaQuery.textScalerOf(context).scale(1) >= 1.25);
              final primaryBtn = FilledButton.tonalIcon(
                onPressed: widget.service != null
                    ? () => _saveSelection(tutor, selection)
                    : null,
                icon: Icon(
                  isSelected
                      ? Icons.edit_note_rounded
                      : Icons.bookmark_add_outlined,
                ),
                label: Text(
                  isSelected ? 'Edit Selection Note' : 'Save Selection',
                ),
              );
              final removeBtn = OutlinedButton.icon(
                onPressed: () => _removeSelection(tutor),
                icon: const Icon(Icons.bookmark_remove_outlined),
                label: const Text('Remove'),
              );

              if (stackButtons) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    primaryBtn,
                    const SizedBox(height: 8),
                    removeBtn,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: primaryBtn),
                  if (isSelected) ...[
                    const SizedBox(width: 10),
                    removeBtn,
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileBody(BuildContext context, Tutor tutor) {
    return ResponsiveContent(
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: ResponsiveLayout.pagePadding(context),
        children: [
          AnimatedFadeSlide(index: 0, child: _buildHeaderCard(context, tutor)),
          const SizedBox(height: 14),
          AnimatedFadeSlide(index: 1, child: _buildDetailsCard(context, tutor)),
          const SizedBox(height: 14),
          AnimatedFadeSlide(
            index: 2,
            child: _buildSelectionCard(context, tutor),
          ),
          const SizedBox(height: 14),
          AnimatedFadeSlide(index: 3, child: _buildVideoCard(context)),
        ],
      ),
    );
  }

  Widget _buildScaffold(BuildContext context, Tutor tutor) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tutor Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit Tutor',
            onPressed: () => _openEditScreen(tutor),
            icon: const Icon(Icons.edit_outlined),
          ),
          if (widget.service != null)
            IconButton(
              tooltip: 'Delete Tutor',
              onPressed: () => _confirmDelete(tutor),
              icon: Icon(
                Icons.delete_outline_rounded,
                color: colors.error,
              ),
            ),
        ],
      ),
      body: _buildProfileBody(context, tutor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    if (service == null) {
      return _buildScaffold(context, widget.tutor);
    }

    return ListenableBuilder(
      listenable: service,
      builder: (context, child) {
        if (service.isLoading) {
          return Scaffold(
            appBar: AppBar(title: const Text('Tutor Profile')),
            body: const LoadingStateView(
              title: 'Loading Tutor Profile...',
              message: 'Fetching tutor information and video links.',
            ),
          );
        }
        final persistedTutor = service.findTutorById(widget.tutor.id);
        if (persistedTutor == null && !_isDeleted) {
          return Scaffold(
            appBar: AppBar(title: const Text('Tutor Profile')),
            body: EmptyStateView(
              icon: Icons.person_off_outlined,
              title: 'Tutor Profile Unavailable',
              message:
                  '${widget.tutor.name} is no longer available on the Tutor Board.',
              actionLabel: 'Go Back',
              onAction: () => Navigator.of(context).pop(),
            ),
          );
        }
        return _buildScaffold(context, persistedTutor ?? widget.tutor);
      },
    );
  }
}
