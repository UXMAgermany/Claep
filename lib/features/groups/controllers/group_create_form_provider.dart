import 'dart:io';

import 'package:flutter_riverpod/legacy.dart';

/// The `_unset` sentinel in copyWith allows setting nullable fields back to
/// null (e.g. removing heroImage).
class GroupCreateFormState {
  final String name;
  final File? heroImage;
  final String description;

  const GroupCreateFormState({
    this.name = '',
    this.heroImage,
    this.description = '',
  });

  /// Whether the user entered anything worth confirming before discarding.
  bool get hasInput =>
      name.trim().isNotEmpty ||
      heroImage != null ||
      description.trim().isNotEmpty;

  bool get isStep1Valid => name.trim().isNotEmpty && name.trim().length <= 60;

  // Image is optional; the getter is kept so `isReadyToSubmit` stays split
  // into three parts.
  bool get isStep2Valid => true;

  bool get isStep3Valid {
    final t = description.trim();
    return t.isNotEmpty && t.length <= 700;
  }

  bool get isReadyToSubmit => isStep1Valid && isStep2Valid && isStep3Valid;

  GroupCreateFormState copyWith({
    String? name,
    Object? heroImage = _unset,
    String? description,
  }) {
    return GroupCreateFormState(
      name: name ?? this.name,
      heroImage:
          identical(heroImage, _unset) ? this.heroImage : heroImage as File?,
      description: description ?? this.description,
    );
  }
}

const Object _unset = Object();

class GroupCreateFormController extends StateNotifier<GroupCreateFormState> {
  GroupCreateFormController() : super(const GroupCreateFormState());

  void setName(String value) => state = state.copyWith(name: value);
  void setHeroImage(File? file) => state = state.copyWith(heroImage: file);
  void setDescription(String value) =>
      state = state.copyWith(description: value);

  void reset() => state = const GroupCreateFormState();
}

final groupCreateFormProvider = StateNotifierProvider.autoDispose<
    GroupCreateFormController, GroupCreateFormState>((ref) {
  return GroupCreateFormController();
});
