import 'dart:io';

import 'package:flutter_riverpod/legacy.dart';
import 'package:claep/features/surveys/models/survey_model.dart';

/// The `_unset` sentinel in copyWith allows resetting nullable fields to null
/// (e.g. publishAt when the toggle is disabled).
class SurveyCreateFormState {
  /// Only sent to the backend when set; for `null` the CMS omits the field and
  /// the post stays global.
  final String? scopeGroupDocumentId;

  /// Separates "not yet decided" from "deliberately chose global", since
  /// `scopeGroupDocumentId=null` means both.
  final bool scopeSelected;

  final SurveyType? type;

  /// Null = not chosen; false = fixed options; true = free-text (users may add
  /// their own). Always null for yesNo/election.
  final bool? allowCustomOptions;

  final File? heroImage;
  final String title;
  final String subTitle;

  /// Defaults to two empty slots (Figma shows two input fields).
  final List<String> options;
  final int maxVotes;

  final DateTime? expiresAt;
  final bool publishLater;
  final DateTime? publishAt;

  const SurveyCreateFormState({
    this.scopeGroupDocumentId,
    this.scopeSelected = false,
    this.type,
    this.allowCustomOptions,
    this.heroImage,
    this.title = '',
    this.subTitle = '',
    this.options = const ['', ''],
    this.maxVotes = 1,
    this.expiresAt,
    this.publishLater = false,
    this.publishAt,
  });

  /// Whether the user entered anything worth confirming before discarding.
  /// A forced scope selection alone doesn't count.
  bool get hasInput =>
      type != null ||
      allowCustomOptions != null ||
      heroImage != null ||
      title.trim().isNotEmpty ||
      subTitle.trim().isNotEmpty ||
      options.any((o) => o.trim().isNotEmpty) ||
      expiresAt != null ||
      publishLater;

  bool get isScopeStepValid => scopeSelected;

  bool get isStep1Valid => type != null;

  /// The mode step is only shown for multiple; skipped (trivially valid) otherwise.
  bool get isStep2Valid {
    if (type != SurveyType.multiple) return true;
    return allowCustomOptions != null;
  }

  /// Title required; multiple/election also need the option rules below and
  /// maxVotes ≥ 1.
  bool get isFormStepValid {
    if (title.trim().isEmpty) return false;
    if (type == SurveyType.yesNo) return true;

    if (type == SurveyType.multiple || type == SurveyType.election) {
      final nonEmptyCount = options.where((o) => o.trim().isNotEmpty).length;
      // Fixed options (or election) need ≥ 2 non-empty entries; free-text
      // multiple may stay empty.
      final requireOptions =
          type == SurveyType.election || allowCustomOptions == false;
      if (requireOptions && nonEmptyCount < 2) return false;
      if (maxVotes < 1) return false;
    }
    return true;
  }

  bool get isScheduleStepValid {
    if (expiresAt == null) return false;
    if (publishLater && publishAt == null) return false;
    return true;
  }

  SurveyCreateFormState copyWith({
    Object? scopeGroupDocumentId = _unset,
    bool? scopeSelected,
    Object? type = _unset,
    Object? allowCustomOptions = _unset,
    Object? heroImage = _unset,
    String? title,
    String? subTitle,
    List<String>? options,
    int? maxVotes,
    Object? expiresAt = _unset,
    bool? publishLater,
    Object? publishAt = _unset,
  }) {
    return SurveyCreateFormState(
      scopeGroupDocumentId: identical(scopeGroupDocumentId, _unset)
          ? this.scopeGroupDocumentId
          : scopeGroupDocumentId as String?,
      scopeSelected: scopeSelected ?? this.scopeSelected,
      type: identical(type, _unset) ? this.type : type as SurveyType?,
      allowCustomOptions: identical(allowCustomOptions, _unset)
          ? this.allowCustomOptions
          : allowCustomOptions as bool?,
      heroImage: identical(heroImage, _unset)
          ? this.heroImage
          : heroImage as File?,
      title: title ?? this.title,
      subTitle: subTitle ?? this.subTitle,
      options: options ?? this.options,
      maxVotes: maxVotes ?? this.maxVotes,
      expiresAt: identical(expiresAt, _unset)
          ? this.expiresAt
          : expiresAt as DateTime?,
      publishLater: publishLater ?? this.publishLater,
      publishAt: identical(publishAt, _unset)
          ? this.publishAt
          : publishAt as DateTime?,
    );
  }
}

const Object _unset = Object();

class SurveyCreateFormController extends StateNotifier<SurveyCreateFormState> {
  SurveyCreateFormController() : super(const SurveyCreateFormState());

  /// Marks the scope step as deliberately passed. `null` means „Alle" (global).
  /// Called on user tap and on auto-skip (JUZ admin without admin groups).
  void setScope(String? groupDocumentId) {
    state = state.copyWith(
      scopeGroupDocumentId: groupDocumentId,
      scopeSelected: true,
    );
  }

  /// Resets mode-/option-specific fields so a previous mode (e.g. free-text)
  /// isn't carried into another type.
  void setType(SurveyType value) {
    state = state.copyWith(
      type: value,
      allowCustomOptions: null,
      options: const ['', ''],
      maxVotes: 1,
    );
  }

  void setAllowCustomOptions(bool value) =>
      state = state.copyWith(allowCustomOptions: value);

  void setHeroImage(File? file) => state = state.copyWith(heroImage: file);

  void setTitle(String value) => state = state.copyWith(title: value);

  void setSubTitle(String value) => state = state.copyWith(subTitle: value);

  void setOption(int index, String value) {
    final next = [...state.options];
    if (index < 0 || index >= next.length) return;
    next[index] = value;
    state = state.copyWith(options: next);
  }

  void addOption() {
    if (state.options.length >= 20) return;
    state = state.copyWith(options: [...state.options, '']);
  }

  void removeOption(int index) {
    if (state.options.length <= 2) return;
    if (index < 0 || index >= state.options.length) return;
    final next = [...state.options]..removeAt(index);
    state = state.copyWith(options: next);
  }

  void setMaxVotes(int value) {
    if (value < 1) return;
    state = state.copyWith(maxVotes: value);
  }

  void setExpiresAt(DateTime date) {
    state = state.copyWith(
      expiresAt: DateTime(date.year, date.month, date.day),
    );
  }

  void setPublishLater(bool value) {
    state = state.copyWith(
      publishLater: value,
      publishAt: value ? state.publishAt : null,
    );
  }

  void setPublishDate(DateTime date) {
    final base = state.publishAt ?? DateTime.now();
    state = state.copyWith(
      publishAt: DateTime(
        date.year,
        date.month,
        date.day,
        base.hour,
        base.minute,
      ),
    );
  }

  void setPublishHour(int hour) {
    final base = state.publishAt ?? DateTime.now();
    state = state.copyWith(
      publishAt: DateTime(base.year, base.month, base.day, hour, base.minute),
    );
  }

  void setPublishMinute(int minute) {
    final base = state.publishAt ?? DateTime.now();
    state = state.copyWith(
      publishAt: DateTime(base.year, base.month, base.day, base.hour, minute),
    );
  }

  void reset() => state = const SurveyCreateFormState();
}

final surveyCreateFormProvider =
    StateNotifierProvider.autoDispose<
      SurveyCreateFormController,
      SurveyCreateFormState
    >((ref) {
      return SurveyCreateFormController();
    });
