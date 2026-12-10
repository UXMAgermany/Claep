import 'dart:io';

/// A wizard content block not yet persisted. Media blocks hold a local `File`
/// (upload happens on final submit); the submit notifier maps these to the
/// feature-specific CMS block (NewsContentBlock, EventContentBlock).
sealed class PendingContentBlock {
  const PendingContentBlock();
}

class PendingContentTextBlock extends PendingContentBlock {
  final String body;
  const PendingContentTextBlock({required this.body});
  PendingContentTextBlock copyWith({String? body}) =>
      PendingContentTextBlock(body: body ?? this.body);
}

class PendingContentMediaBlock extends PendingContentBlock {
  final File file;
  final bool isVideo;
  const PendingContentMediaBlock({required this.file, required this.isVideo});
}
