import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:claep/shared/widgets/pattern_aware_scaffold.dart';
import 'package:claep/shared/widgets/sub_page_app_bar.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/widgets/text.dart';

@RoutePage()
class ProfileSettingsAddressPage extends StatelessWidget {
  const ProfileSettingsAddressPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PatternAwareScaffold(
      appBar: SubPageAppBar(titleText: "Adressen"),
      body: SafeArea(
        child: ListView(
          children: [
            Container(
              padding: EdgeInsets.only(top: 16, bottom: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TitleMedium(text: "UXMA GmbH & Co. KG"),
                  SizedBox(height: 8),
                  BodyMedium(
                    text: "Düvelsbeker Weg 12\n24105 Kiel\n+49 431 80002-0",
                  ),
                ],
              ).withPaddingX(16),
            ),
          ],
        ).withPaddingY(16),
      ),
    );
  }
}
