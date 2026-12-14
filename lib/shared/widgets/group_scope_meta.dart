import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/widgets/text.dart';

/// Meta row showing a post's assigned group. Renders nothing — including its
/// [topSpacing] — when [groupName] is empty or the Gemeinde has no groups, so
/// callers can drop it into any card body without their own checks.
class GroupScopeMeta extends ConsumerWidget {
  final String? groupName;
  final double topSpacing;

  const GroupScopeMeta({
    super.key,
    required this.groupName,
    this.topSpacing = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = groupName;
    if (name == null || name.isEmpty) return const SizedBox.shrink();
    if (!ref.watch(tenantFeaturesProvider).isEnabled(TenantFeature.groups)) {
      return const SizedBox.shrink();
    }

    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: EdgeInsets.only(top: topSpacing),
      child: Semantics(
        label: 'Aus der Gruppe $name',
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.groups_outlined, size: 12, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: BodySmall(text: name, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
