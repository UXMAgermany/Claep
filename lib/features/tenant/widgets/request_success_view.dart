import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:claep/shared/widgets/create_page_app_bar.dart';
import 'package:claep/shared/widgets/text.dart';

/// Confirmation after sending a form of „Gemeinde nicht dabei?“ (Figma
/// 63946:105132), laid out like the success view of the create wizards.
/// The headline is announced, as VoiceOver's focus was on the send button,
/// which is gone now.
class RequestSuccessView extends StatefulWidget {
  const RequestSuccessView({
    super.key,
    required this.title,
    required this.headline,
    required this.message,
  });

  final String title;
  final String headline;
  final String message;

  @override
  State<RequestSuccessView> createState() => _RequestSuccessViewState();
}

class _RequestSuccessViewState extends State<RequestSuccessView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SemanticsService.sendAnnouncement(
        View.of(context),
        widget.headline,
        TextDirection.ltr,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.surfaceBright,
      appBar: CreatePageAppBar(
        title: widget.title,
        onClose: () => Navigator.of(context).pop(),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: BodyMedium(text: widget.headline),
              ),
              const SizedBox(height: 20),
              BodyMedium(text: widget.message),
              Expanded(
                child: Center(
                  child: ExcludeSemantics(
                    child: Icon(
                      Icons.check_circle,
                      size: 160,
                      color: colors.primary,
                    ),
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
}
