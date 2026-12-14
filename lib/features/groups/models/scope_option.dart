import 'package:claep/features/groups/models/group_model.dart';

/// An option in the group-selection stepper. [GlobalScopeOption] („Alle") posts
/// without a group binding, globally visible, offered to JUZ admins only;
/// [GroupScopeOption] binds the post to one group.
sealed class ScopeOption {
  const ScopeOption();

  /// Document ID of the target group. `null` for [GlobalScopeOption].
  String? get groupDocumentId;

  String get displayLabel;

  bool get isGlobal => this is GlobalScopeOption;
}

class GlobalScopeOption extends ScopeOption {
  const GlobalScopeOption();

  @override
  String? get groupDocumentId => null;

  @override
  String get displayLabel => 'Alle';
}

class GroupScopeOption extends ScopeOption {
  final Group group;

  const GroupScopeOption(this.group);

  @override
  String? get groupDocumentId => group.documentId;

  @override
  String get displayLabel => group.name;
}
