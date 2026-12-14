import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/home/widgets/home_section_button.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/widgets/text.dart';

/// Home-tab section scaffold shared by the logged-in and logged-out Home.
///
/// Owns the header, the loading/empty/error handling and the "see all" button.
/// The per-item card — and whatever it needs (seen-tracking, tap target,
/// login gating) — comes from [itemBuilder], which differs between the two
/// Home variants. [select] trims the feed to the previewed entries.
class HomeSection<T> extends StatelessWidget {
  const HomeSection({
    super.key,
    required this.title,
    required this.items,
    required this.select,
    required this.itemBuilder,
    required this.seeAllLabel,
    required this.onSeeAll,
  });

  final String title;
  final AsyncValue<List<T>> items;
  final List<T> Function(List<T> all) select;
  final Widget Function(T item) itemBuilder;
  final String seeAllLabel;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return items.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(),
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          ),
        ],
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (all) {
        final selected = select(all);
        if (selected.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            ...selected.map(itemBuilder),
            HomeSectionButton(
              label: seeAllLabel,
              onPressed: onSeeAll,
            ).withPadding(16, 8, 16, 24),
          ],
        );
      },
    );
  }

  Widget _header() {
    return Semantics(
      header: true,
      child: HeadlineSmallEmphasized(text: title),
    ).withPadding(16, 16, 16, 8);
  }
}
