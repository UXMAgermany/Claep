import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:claep/features/groups/controllers/groups_provider.dart';
import 'package:claep/features/groups/models/scope_option.dart';
import 'package:claep/features/groups/widgets/group_scope_step.dart';
import 'package:claep/features/news/controllers/news_create_form_provider.dart';
import 'package:claep/features/news/controllers/news_provider.dart';
import 'package:claep/features/news/screens/news_create/step1_category.dart';
import 'package:claep/features/news/screens/news_create/step2_basic_info.dart';
import 'package:claep/features/news/screens/news_create/step3_content.dart';
import 'package:claep/features/news/screens/news_create/step4_publish.dart';
import 'package:claep/shared/extensions/snackbar_extension.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/services/media_picker.dart';
import 'package:claep/shared/widgets/create_page_app_bar.dart';
import 'package:claep/shared/widgets/discard_creation_dialog.dart';
import 'package:claep/shared/widgets/media_source_sheet.dart';
import 'package:claep/shared/widgets/text.dart';

@RoutePage()
class NewsCreatePage extends ConsumerStatefulWidget {
  const NewsCreatePage({super.key});

  @override
  ConsumerState<NewsCreatePage> createState() => _NewsCreatePageState();
}

class _NewsCreatePageState extends ConsumerState<NewsCreatePage> {
  static const _stepCountWithoutScope = 4;

  final _pageController = PageController();
  final _mediaPicker = MediaPicker();
  int _currentStep = 0;
  bool _success = false;
  DateTime? _scheduledAt;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _currentStep = step);
    _pageController.jumpToPage(step);
  }

  /// Show the scope step when the user has more than one option, or their one
  /// option is a concrete group (a group admin passes through it even with a
  /// single own group).
  bool _shouldShowScopeStep(List<ScopeOption> options) {
    if (options.isEmpty) return false;
    if (options.length == 1 && options.first.isGlobal) return false;
    return true;
  }

  Future<void> _onPrimaryPressed(int stepCount) async {
    if (_currentStep < stepCount - 1) {
      _goToStep(_currentStep + 1);
      return;
    }
    await _submit();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final form = ref.read(newsCreateFormProvider);
    final entry = await ref.read(newsCreateProvider.notifier).submit(form);
    if (!mounted) return;

    if (entry != null) {
      setState(() {
        _success = true;
        _scheduledAt = form.publishLater ? form.publishAt : null;
      });
      return;
    }

    final error = ref.read(newsCreateProvider).error;
    final message = error is AppException
        ? error.message
        : 'News konnte nicht erstellt werden.';
    context.showAppSnackbar(message);
  }

  Future<File?> _pickImageWithFeedback(
    ImageSource source, {
    CropAspectRatio? aspectRatio,
  }) async {
    try {
      return await _mediaPicker.pickImage(source, aspectRatio: aspectRatio);
    } on AppException catch (e) {
      if (!mounted) return null;
      context.showAppSnackbar(e.message);
      return null;
    }
  }

  Future<File?> _pickVideoWithFeedback(ImageSource source) async {
    try {
      return await _mediaPicker.pickVideo(source);
    } on AppException catch (e) {
      if (!mounted) return null;
      context.showAppSnackbar(e.message);
      return null;
    }
  }

  Future<({File file, bool isVideo})?> _pickBlockMedia() async {
    final choice = await askMediaChoice(context);
    if (choice == null) return null;

    switch (choice) {
      case MediaChoice.imageGallery:
        final f = await _pickImageWithFeedback(
          ImageSource.gallery,
          aspectRatio: const CropAspectRatio(ratioX: 4, ratioY: 3),
        );
        return f == null ? null : (file: f, isVideo: false);
      case MediaChoice.imageCamera:
        final f = await _pickImageWithFeedback(
          ImageSource.camera,
          aspectRatio: const CropAspectRatio(ratioX: 4, ratioY: 3),
        );
        return f == null ? null : (file: f, isVideo: false);
      case MediaChoice.videoGallery:
        final f = await _pickVideoWithFeedback(ImageSource.gallery);
        return f == null ? null : (file: f, isVideo: true);
      case MediaChoice.videoCamera:
        final f = await _pickVideoWithFeedback(ImageSource.camera);
        return f == null ? null : (file: f, isVideo: true);
    }
  }

  bool _isCurrentStepValid(NewsCreateFormState s, bool showScopeStep) {
    if (showScopeStep && _currentStep == 0) return s.isScopeStepValid;
    final originalStep = showScopeStep ? _currentStep - 1 : _currentStep;
    switch (originalStep) {
      case 0:
        return s.isStep1Valid;
      case 1:
        return s.isStep2Valid;
      case 2:
        return s.isStep3Valid;
      case 3:
        return s.isStep4Valid;
      default:
        return false;
    }
  }

  /// Confirms before discarding when the form has input, then pops.
  Future<void> _handleClose() async {
    if (ref.read(newsCreateFormProvider).hasInput) {
      final discard = await confirmDiscardCreation(context);
      if (!discard) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_success) return _buildSuccessView(context);

    // Scope options must be final before deciding on the scope step + auto-skip,
    // else a race condition (see the survey stepper).
    if (!ref.watch(scopeOptionsReadyProvider)) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: CreatePageAppBar(
          title: 'News erstellen',
          onClose: () => Navigator.of(context).pop(),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final state = ref.watch(newsCreateFormProvider);
    final controller = ref.read(newsCreateFormProvider.notifier);
    final submitting = ref.watch(newsCreateProvider).isLoading;
    final scopeOptions = ref.watch(scopeOptionsProvider);
    final showScopeStep = _shouldShowScopeStep(scopeOptions);

    // No scope step → scope is implicitly global (null); set scopeSelected so
    // the submit path stays consistent.
    if (!showScopeStep && !state.scopeSelected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.setScope(null);
      });
    }

    final stepCount = _stepCountWithoutScope + (showScopeStep ? 1 : 0);
    final isLast = _currentStep == stepCount - 1;
    final canAdvance = _isCurrentStepValid(state, showScopeStep) && !submitting;

    return PopScope(
      // Empty form: back swipe and back button leave directly. With input
      // the pop is blocked; the back button and the close icon confirm first.
      canPop: !state.hasInput,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || submitting) return;
        await _handleClose();
      },
      child: Stack(
        children: [
          Scaffold(
            // Parent MainPage scaffold already handles the keyboard inset;
            // without this flag the inset is subtracted twice (footer button
            // jumps when the keyboard opens).
            resizeToAvoidBottomInset: false,
            appBar: CreatePageAppBar(
              title: 'News erstellen',
              onClose: submitting ? null : _handleClose,
            ),
            body: AbsorbPointer(
              absorbing: submitting,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => FocusScope.of(context).unfocus(),
                child: Column(
                  children: [
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        onPageChanged: (i) => setState(() => _currentStep = i),
                        children: [
                          if (showScopeStep)
                            GroupScopeStep(
                              title: 'Für wen willst du die News erstellen?',
                              selectedGroupDocumentId:
                                  state.scopeGroupDocumentId,
                              selected: state.scopeSelected,
                              onSelect: (o) =>
                                  controller.setScope(o.groupDocumentId),
                            ),
                          NewsCreateStep1Category(
                            selected: state.category,
                            onSelect: controller.setCategory,
                          ),
                          NewsCreateStep2BasicInfo(
                            state: state,
                            onTitleChanged: controller.setTitle,
                            onIntroChanged: controller.setIntroText,
                            onPickHero: () async {
                              final source = await askImageSource(context);
                              if (source == null) return;
                              final file = await _pickImageWithFeedback(
                                source,
                                aspectRatio: const CropAspectRatio(
                                  ratioX: 16,
                                  ratioY: 9,
                                ),
                              );
                              if (file != null) controller.setHeroImage(file);
                            },
                            onRemoveHero: () => controller.setHeroImage(null),
                          ),
                          NewsCreateStep3Content(
                            state: state,
                            onLeadChanged: controller.setLeadText,
                            onUpdateText: controller.updateTextBlock,
                            onAddText: controller.addTextBlock,
                            onAddMedia: () async {
                              final picked = await _pickBlockMedia();
                              if (picked == null) return;
                              controller.addMediaBlock(
                                file: picked.file,
                                isVideo: picked.isVideo,
                              );
                            },
                            onRemoveBlock: controller.removeBlock,
                          ),
                          NewsCreateStep4Publish(
                            state: state,
                            onToggle: controller.setPublishLater,
                            onPickDate: () =>
                                _pickDate(context, controller, state),
                            onPickHour: controller.setPublishHour,
                            onPickMinute: controller.setPublishMinute,
                          ),
                        ],
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_currentStep > 0) ...[
                              OutlinedButton(
                                onPressed: submitting
                                    ? null
                                    : () => _goToStep(_currentStep - 1),
                                child: const Text('Zurück'),
                              ),
                              const SizedBox(width: 12),
                            ],
                            FilledButton(
                              onPressed: canAdvance
                                  ? () => _onPrimaryPressed(stepCount)
                                  : null,
                              child: Text(
                                isLast ? 'Veröffentlichen' : 'Weiter',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (submitting)
            const Positioned.fill(
              child: AbsorbPointer(
                child: ColoredBox(
                  color: Color(0x44000000),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    NewsCreateFormController controller,
    NewsCreateFormState state,
  ) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: state.publishAt ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (date == null) return;
    controller.setPublishDate(date);
  }

  Widget _buildSuccessView(BuildContext context) {
    final theme = Theme.of(context);
    final scheduledAt = _scheduledAt;
    final message = scheduledAt != null
        ? 'Deine News wird am ${_formatScheduled(scheduledAt)} Uhr veröffentlicht.\n'
              'Falls du sie nachträglich ändern oder löschen möchtest, nutze das CMS.'
        : 'Deine News wurde veröffentlicht.\n'
              'Falls du sie nachträglich ändern oder löschen möchtest, nutze das CMS.';

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceBright,
      appBar: CreatePageAppBar(
        title: 'News erstellen',
        onClose: () => Navigator.of(context).pop(),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BodyMedium(text: message),
              Expanded(
                child: Center(
                  child: Icon(
                    Icons.check_circle,
                    size: 160,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Schließen'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatScheduled(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}.${two(dt.month)}.${dt.year} um '
        '${two(dt.hour)}:${two(dt.minute)}';
  }
}
