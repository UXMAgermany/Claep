import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/shared/widgets/pattern_aware_scaffold.dart';
import 'package:claep/shared/widgets/sub_page_app_bar.dart';
import 'package:claep/shared/controllers/background_provider.dart';
import 'package:claep/shared/models/background_pattern.dart';
import 'package:claep/shared/widgets/pattern_background.dart';
import 'package:claep/shared/theme/pattern_colors.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/widgets/text.dart';

@RoutePage()
class ProfileSettingsBackgroundPage extends ConsumerStatefulWidget {
  const ProfileSettingsBackgroundPage({super.key});

  @override
  ConsumerState<ProfileSettingsBackgroundPage> createState() => _PageState();
}

class _PageState extends ConsumerState<ProfileSettingsBackgroundPage> {
  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final current = ref.watch(backgroundProvider).resolve(brightness);
    final backgroundNotifier = ref.read(backgroundProvider.notifier);

    void updateBackground(BackgroundPattern? pattern) {
      (brightness == Brightness.dark)
          ? backgroundNotifier.setDarkBackground(pattern)
          : backgroundNotifier.setLightBackground(pattern);
    }

    Widget buildPatternOption(BackgroundPattern pattern) {
      return Semantics(
        button: true,
        selected: current == pattern,
        label:
            '${Theme.of(context).extension<PatternColors>()!.byVariant(pattern.variant).label}, ${pattern.size.label}',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () => updateBackground(pattern),
          child: Container(
            width: 80,
            height: 160,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(7)),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                width: 2,
                color: current == pattern
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
              ),
            ),
            child: PatternBackground(pattern: pattern),
          ),
        ),
      );
    }

    Widget buildKeineOption() {
      return Semantics(
        button: true,
        selected: current == null,
        label: 'Kein Muster',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () => updateBackground(null),
          child: Container(
            height: 160,
            width: 80,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: current == null
                  ? Border.all(
                      width: 2,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(
              Icons.not_interested,
              size: 24,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      );
    }

    return PatternAwareScaffold(
      appBar: SubPageAppBar(titleText: "Hintergrund"),
      body: ListView(
        children: [
          Container(
            padding: EdgeInsets.only(top: 16, bottom: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
            ),
            child: Column(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final size in PatternSize.values) ...[
                      if (size != PatternSize.values.first)
                        SizedBox(height: 32),
                      BodyLarge(text: size.label),
                      SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          spacing: 16,
                          children: [
                            if (current?.size == size) buildKeineOption(),
                            for (final variant in PatternVariant.values)
                              buildPatternOption(
                                BackgroundPattern(size, variant),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 16),
              ],
            ).withPaddingX(16),
          ),
        ],
      ).withPaddingY(16),
    );
  }
}
