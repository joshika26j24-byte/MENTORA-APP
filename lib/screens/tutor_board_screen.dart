import 'package:material_ui/material_ui.dart';

import '../models/tutor.dart';
import '../routes/app_routes.dart';
import '../services/external_url_launcher.dart';
import '../services/mentora_service.dart';
import '../utils/responsive.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/delete_tutor_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/loading_state_view.dart';
import '../widgets/save_selection_dialog.dart';
import '../widgets/section_header.dart';
import '../widgets/subject_filter_bar.dart';
import '../widgets/tutor_profile_card.dart';
import 'tutor_profile_screen.dart';

/// Displays tutor profiles with instant search and subject-based filtering.
class TutorBoardScreen extends StatefulWidget {
  /// Creates a [TutorBoardScreen].
  const TutorBoardScreen({
    super.key,
    this.service,
    this.onAddTutor,
    this.urlLauncher,
  });

  /// Shared Mentora service supplying registered tutor profiles.
  final MentoraService? service;

  /// Optional callback to navigate to the Add Tutor screen when empty.
  final VoidCallback? onAddTutor;

  /// Optional URL launcher passed to opened tutor profiles.
  final ExternalUrlLauncher? urlLauncher;

  @override
  State<TutorBoardScreen> createState() => _TutorBoardScreenState();
}

class _TutorBoardScreenState extends State<TutorBoardScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedSubject;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  void _clearSubjectFilter() {
    setState(() => _selectedSubject = null);
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedSubject = null;
    });
  }

  Future<void> _confirmDelete(BuildContext context, Tutor tutor) async {
    final confirmed = await showDeleteTutorDialog(
      context,
      tutorName: tutor.name,
    );
    if (!confirmed || !context.mounted) return;
    widget.service?.deleteTutor(tutor.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${tutor.name} deleted')),
    );
  }

  Future<void> _toggleSelection(BuildContext context, Tutor tutor) async {
    final service = widget.service;
    if (service == null) return;

    if (service.isTutorSelected(tutor.id)) {
      service.removeTutorSelection(tutor.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${tutor.name} removed from saved selections')),
      );
      return;
    }

    final note = await showSaveSelectionDialog(
      context,
      tutorName: tutor.name,
    );
    if (note == null || !context.mounted) return;

    service.saveTutorSelection(tutor, decisionNote: note);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${tutor.name} saved to My Records')),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search by tutor name or subject',
        prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: _clearSearch,
                icon: const Icon(Icons.clear_rounded),
              )
            : null,
      ),
    );
  }

  Widget _buildBoard(BuildContext context, MentoraService? activeService) {
    if (activeService != null && activeService.isLoading) {
      return const LoadingStateView(
        title: 'Loading Tutor Board...',
        message: 'Fetching mentor profiles and subject filters.',
      );
    }

    final horizontal = ResponsiveLayout.horizontalPadding(context);
    final allTutors = activeService?.tutors ?? const <Tutor>[];
    if (allTutors.isEmpty) {
      return ResponsiveContent(
        child: Padding(
          padding: EdgeInsets.all(horizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'Tutor Board',
                subtitle: 'Browse available mentors and subjects',
                icon: Icons.school_outlined,
              ),
              Expanded(
                child: EmptyStateView(
                  icon: Icons.school_outlined,
                  title: 'No tutors listed yet',
                  message:
                      'Tutors added to Mentora will appear on this board.',
                  actionLabel:
                      widget.onAddTutor != null ? 'Register Tutor' : null,
                  onAction: widget.onAddTutor,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final subjects = activeService!.distinctSubjects;
    String? activeSubject;
    if (_selectedSubject != null) {
      final selectedKey = _selectedSubject!.trim().toLowerCase();
      for (final subject in subjects) {
        if (subject.toLowerCase() == selectedKey) {
          activeSubject = subject;
          break;
        }
      }
    }
    final tutors = activeService.filterTutors(
      query: _searchQuery,
      subject: activeSubject,
    );
    final isSearching = _searchQuery.trim().isNotEmpty;
    final hasFilters = isSearching || activeSubject != null;
    final subtitle = hasFilters
        ? 'Showing ${tutors.length} of ${allTutors.length} tutors'
        : '${allTutors.length} mentors available across subjects';

    final String emptyActionLabel;
    final VoidCallback emptyAction;
    if (isSearching && activeSubject != null) {
      emptyActionLabel = 'Clear Filters';
      emptyAction = _clearAllFilters;
    } else if (activeSubject != null) {
      emptyActionLabel = 'Clear Filter';
      emptyAction = _clearSubjectFilter;
    } else {
      emptyActionLabel = 'Clear Search';
      emptyAction = _clearSearch;
    }

    return ResponsiveContent(
      child: CustomScrollView(
        key: const PageStorageKey<String>('tutor_board_screen'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, 16, horizontal, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Tutor Board',
                    subtitle: subtitle,
                    icon: Icons.school_outlined,
                  ),
                  const SizedBox(height: 12),
                  _buildSearchField(context),
                  const SizedBox(height: 12),
                  SubjectFilterBar(
                    subjects: subjects,
                    selectedSubject: activeSubject,
                    hasActiveFilters: hasFilters,
                    onSelected: (subject) =>
                        setState(() => _selectedSubject = subject),
                    onClearFilters: _clearAllFilters,
                  ),
                ],
              ),
            ),
          ),
          if (tutors.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.search_off_rounded,
                title: 'No matching tutors',
                message:
                    'No tutors matched the current search or subject filter.',
                actionLabel: emptyActionLabel,
                onAction: emptyAction,
                secondaryActionLabel:
                    widget.onAddTutor != null ? 'Add Tutor' : null,
                onSecondaryAction: widget.onAddTutor,
                scrollable: false,
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 20),
              sliver: SliverList.separated(
                itemCount: tutors.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final tutor = tutors[index];
                  return AnimatedFadeSlide(
                    index: index,
                    child: TutorProfileCard(
                      tutor: tutor,
                      isSelected: activeService.isTutorSelected(tutor.id),
                      onTap: () => Navigator.of(context).push(
                        AppRoutes.smoothRoute<void>(
                          TutorProfileScreen(
                            tutor: tutor,
                            service: activeService,
                            urlLauncher: widget.urlLauncher,
                          ),
                        ),
                      ),
                      onToggleSelect: () => _toggleSelection(context, tutor),
                      onDelete: () => _confirmDelete(context, tutor),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeService = widget.service;
    if (activeService == null) {
      return _buildBoard(context, null);
    }

    return ListenableBuilder(
      listenable: activeService,
      builder: (context, child) => _buildBoard(context, activeService),
    );
  }
}
