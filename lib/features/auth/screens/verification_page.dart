import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:claep/features/auth/models/verification_texts.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/widgets/pattern_aware_scaffold.dart';
import 'package:claep/shared/widgets/sub_page_app_bar.dart';
import 'package:claep/shared/widgets/text.dart';

@RoutePage()
class VerificationPage extends StatelessWidget {
  const VerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PatternAwareScaffold(
      appBar: SubPageAppBar(titleText: "Verifizierung"),
      body: ListView(
        children: [
          SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TitleSmall(text: kVerificationRequiredText).withPaddingBottom(16),
                TitleSmall(text: '$kVerificationWhyTitle\n$kVerificationWhyText'),
              ],
            ).withPadding(16, 16, 16, 16),
          ),
        ],
      ),
    );
  }
}
