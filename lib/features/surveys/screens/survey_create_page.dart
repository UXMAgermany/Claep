import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:claep/features/groups/controllers/groups_provider.dart';
import 'package:claep/features/groups/models/scope_option.dart';
import 'package:claep/features/groups/widgets/group_scope_step.dart';
import 'package:claep/features/surveys/controllers/survey_create_form_provider.dart';
import 'package:claep/features/surveys/controllers/survey_create_provider.dart';
import 'package:claep/features/surveys/models/survey_model.dart';
import 'package:claep/features/surveys/screens/survey_create/step1_type.dart';
import 'package:claep/features/surveys/screens/survey_create/step2_mode.dart';
import 'package:claep/features/surveys/screens/survey_create/step_form.dart';
import 'package:claep/features/surveys/screens/survey_create/step_schedule.dart';
import 'package:claep/features/surveys/screens/survey_create/step_success.dart';
import 'package:claep/shared/extensions/snackbar_extension.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/services/media_picker.dart';
import 'package:claep/shared/widgets/create_page_app_bar.dart';
import 'package:claep/shared/widgets/discard_creation_dialog.dart';
import 'package:claep/shared/widgets/media_source_sheet.dart';

@RoutePage()
class SurveyCreatePage extends ConsumerStatefulWidget {
  const SurveyCreatePage({super.key});

  @override
  ConsumerState<SurveyCreatePage> createState() => _SurveyCreatePageState();
}

/// The step sequence is assembled from type and scope — see [_stepSequence].
enum _SurveyStep { scope, type, mode, form, schedule }

class _SurveyCreatePageState extends ConsumerState<SurveyCreatePage> {
  int _currentIndex = 0;
  final _mediaPicker = MediaPicker();

  bool _success = false;

  /// Snapshot for the success screen; the provider may autoDispose after close.
  SurveyType? _submittedType;
  bool _submittedAllowCustomOptions = false;
  DateTime? _submittedScheduledAt;

  /// Step order by type and scope visibility. The mode step is only inserted
  /// for `multiple`.
  List<_SurveyStep> _stepSequence(
    SurveyCreateFormState state,
    bool showScopeStep,
  ) {
    return [
      if (showScopeStep) _SurveyStep.scope,
      _SurveyStep.type,
      if (state.type == SurveyType.multiple) _SurveyStep.mode,
      _SurveyStep.form,
      _SurveyStep.schedule,
    ];
  }

  /// Show the scope step when the user has more than one option, or their one
  /// option is a concrete group (a group admin passes through even with a
  /// single own group).
  bool _shouldShowScopeStep(List<ScopeOption> options) {
    if (options.isEmpty) return false;
    if (options.length == 1 && options.first.isGlobal) return false;
    return true;
  }

  bool _isStepValid(_SurveyStep step, SurveyCreateFormState state) {
    switch (step) {
      case _SurveyStep.scope:
        return state.isScopeStepValid;
      case _SurveyStep.type:
        return state.isStep1Valid;
      case _SurveyStep.mode:
        return state.isStep2Valid;
      case _SurveyStep.form:
        return state.isFormStepValid;
      case _SurveyStep.schedule:
        return state.isScheduleStepValid;
    }
  }

  /// AppBar subtitle reflecting type/mode (Figma 61311:61959/62708/63702/
  /// 63202/62500); null until a type is chosen.
  String? _subtitleFor(SurveyCreateFormState state) {
    final type = state.type;
    if (type == null) return null;
    switch (type) {
      case SurveyType.yesNo:
        return 'JÄP/NÖ-Umfrage';
      case SurveyType.election:
        return 'Wahl';
      case SurveyType.multiple:
        final mode = state.allowCustomOptions;
        if (mode == null) return null;
        return mode ? 'Freitext-Optionen' : 'Festgelegte Optionen';
    }
  }

  Future<File?> _pickImageWithFeedback(ImageSource source) async {
    try {
      return await _mediaPicker.pickImage(
        source,
        aspectRatio: const CropAspectRatio(ratioX: 4, ratioY: 3),
      );
    } on AppException catch (e) {
      if (!mounted) return null;
      context.showAppSnackbar(e.message);
      return null;
    }
  }

  Future<void> _onPickHero(SurveyCreateFormController controller) async {
    final source = await askImageSource(context);
    if (source == null) return;
    final file = await _pickImageWithFeedback(source);
    if (file != null) controller.setHeroImage(file);
  }

  Future<void> _pickExpiresAt(
    SurveyCreateFormController controller,
    SurveyCreateFormState state,
  ) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: state.expiresAt ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (date == null) return;
    controller.setExpiresAt(date);
  }

  Future<void> _pickPublishDate(
    SurveyCreateFormController controller,
    SurveyCreateFormState state,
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

  Widget _buildStep(
    _SurveyStep step,
    SurveyCreateFormState state,
    SurveyCreateFormController controller,
  ) {
    switch (step) {
      case _SurveyStep.scope:
        return GroupScopeStep(
          title: 'Für wen willst du die Umfrage erstellen?',
          selectedGroupDocumentId: state.scopeGroupDocumentId,
          selected: state.scopeSelected,
          onSelect: (option) => controller.setScope(option.groupDocumentId),
        );
      case _SurveyStep.type:
        return SurveyCreateStep1Type(
          selected: state.type,
          onSelect: (t) {
            controller.setType(t);
            // Reset the index if we were further along (e.g. switching to yesNo
            // after seeing the mode step). Jumping back to scope is fine —
            // scopeSelected is already true.
            final firstStepIndex = state.scopeSelected ? 1 : 0;
            setState(() => _currentIndex = firstStepIndex);
          },
        );
      case _SurveyStep.mode:
        return SurveyCreateStep2Mode(
          allowCustomOptions: state.allowCustomOptions,
          onSelect: controller.setAllowCustomOptions,
        );
      case _SurveyStep.form:
        return SurveyCreateStepForm(
          state: state,
          onTitleChanged: controller.setTitle,
          onSubTitleChanged: controller.setSubTitle,
          onPickHero: () => _onPickHero(controller),
          onRemoveHero: () => controller.setHeroImage(null),
          onOptionChanged: controller.setOption,
          onAddOption: controller.addOption,
          onRemoveOption: controller.removeOption,
          onMaxVotesChanged: controller.setMaxVotes,
        );
      case _SurveyStep.schedule:
        return SurveyCreateStepSchedule(
          state: state,
          onPickExpiresAt: () => _pickExpiresAt(controller, state),
          onTogglePublishLater: controller.setPublishLater,
          onPickPublishDate: () => _pickPublishDate(controller, state),
          onPickPublishHour: controller.setPublishHour,
          onPickPublishMinute: controller.setPublishMinute,
        );
    }
  }

  void _onPrimaryPressed(
    _SurveyStep currentStep,
    List<_SurveyStep> sequence,
    SurveyCreateFormState state,
  ) {
    if (currentStep == _SurveyStep.schedule) {
      _submit(state);
      return;
    }
    _goToNext(sequence);
  }

  void _goToNext(List<_SurveyStep> sequence) {
    FocusScope.of(context).unfocus();
    if (_currentIndex >= sequence.length - 1) return;
    setState(() => _currentIndex += 1);
  }

  void _goToPrevious() {
    FocusScope.of(context).unfocus();
    if (_currentIndex == 0) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _currentIndex -= 1);
  }

  Future<void> _submit(SurveyCreateFormState form) async {
    FocusScope.of(context).unfocus();
    final entry = await ref.read(surveyCreateProvider.notifier).submit(form);
    if (!mounted) return;

    if (entry != null) {
      setState(() {
        _success = true;
        _submittedType = form.type;
        _submittedAllowCustomOptions = form.allowCustomOptions ?? false;
        _submittedScheduledAt = form.publishLater ? form.publishAt : null;
      });
      return;
    }

    final error = ref.read(surveyCreateProvider).error;
    final message = error is AppException
        ? error.message
        : 'Umfrage konnte nicht erstellt werden.';
    context.showAppSnackbar(message);
  }

  /// Confirms before discarding when the form has input, then pops.
  Future<void> _handleClose() async {
    if (ref.read(surveyCreateFormProvider).hasInput) {
      final discard = await confirmDiscardCreation(context);
      if (!discard) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_success) return _buildSuccessView(context);

    // Scope options must be final before deciding on the scope step: else we'd
    // auto-skip to "global only" and only later notice admin groups exist.
    if (!ref.watch(scopeOptionsReadyProvider)) {
      return Scaffold(
        appBar: CreatePageAppBar(
          title: 'Umfrage erstellen',
          onClose: () => Navigator.of(context).pop(),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final state = ref.watch(surveyCreateFormProvider);
    final controller = ref.read(surveyCreateFormProvider.notifier);
    final submitting = ref.watch(surveyCreateProvider).isLoading;
    final scopeOptions = ref.watch(scopeOptionsProvider);

    final showScopeStep = _shouldShowScopeStep(scopeOptions);
    // No scope step → scope is implicitly global (null); mark it deliberately
    // passed so the stepper doesn't stall in an invalid state.
    if (!showScopeStep && !state.scopeSelected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.setScope(null);
      });
    }

    final sequence = _stepSequence(state, showScopeStep);
    // Clamp in case a type change shortened the sequence and made the index
    // invalid.
    final safeIndex = _currentIndex.clamp(0, sequence.length - 1);
    final currentStep = sequence[safeIndex];
    final canAdvance = _isStepValid(currentStep, state) && !submitting;
    final subtitle = _subtitleFor(state);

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
            appBar: CreatePageAppBar(
              title: 'Umfrage erstellen',
              subtitle: subtitle,
              onClose: submitting ? null : _handleClose,
            ),
            body: AbsorbPointer(
              absorbing: submitting,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => FocusScope.of(context).unfocus(),
                child: Column(
                  children: [
                    Expanded(child: _buildStep(currentStep, state, controller)),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton(
                              onPressed: submitting ? null : _goToPrevious,
                              child: const Text('Zurück'),
                            ),
                            const SizedBox(width: 12),
                            FilledButton(
                              onPressed: canAdvance
                                  ? () => _onPrimaryPressed(
                                      currentStep,
                                      sequence,
                                      state,
                                    )
                                  : null,
                              child: Text(
                                currentStep == _SurveyStep.schedule
                                    ? 'Veröffentlichen'
                                    : 'Weiter',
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

  Widget _buildSuccessView(BuildContext context) {
    final theme = Theme.of(context);
    final type = _submittedType;
    if (type == null) {
      // Should not happen — _success is only set on a successful submit with a
      // valid type. Fallback: close.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
      return const SizedBox.shrink();
    }
    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceBright,
      appBar: CreatePageAppBar(
        title: 'Umfrage erstellen',
        subtitle: _successSubtitle(type, _submittedAllowCustomOptions),
        onClose: () => Navigator.of(context).pop(),
      ),
      body: SurveyCreateStepSuccess(
        type: type,
        allowCustomOptions: _submittedAllowCustomOptions,
        scheduledAt: _submittedScheduledAt,
        onClose: () => Navigator.of(context).pop(),
      ),
    );
  }

  String _successSubtitle(SurveyType type, bool allowCustomOptions) {
    switch (type) {
      case SurveyType.yesNo:
        return 'JÄP/NÖ-Umfrage';
      case SurveyType.election:
        return 'Wahl';
      case SurveyType.multiple:
        return allowCustomOptions
            ? 'Freitext-Optionen'
            : 'Festgelegte Optionen';
    }
  }
}
