import 'package:flutter/material.dart';
import 'package:claep/shared/models/pending_content_block.dart';
import 'package:claep/shared/widgets/video_thumbnail.dart';

/// Tile for a [PendingContentBlock] in a wizard: text editable inline, media
/// shows a thumbnail. [textLabel] sets the text field's label (e.g. "News-Text").
class ContentBlockTile extends StatefulWidget {
  final PendingContentBlock block;
  final ValueChanged<String> onChangedText;
  final VoidCallback onRemove;
  final String textLabel;

  const ContentBlockTile({
    super.key,
    required this.block,
    required this.onChangedText,
    required this.onRemove,
    this.textLabel = 'Text',
  });

  @override
  State<ContentBlockTile> createState() => _ContentBlockTileState();
}

class _ContentBlockTileState extends State<ContentBlockTile> {
  TextEditingController? _ctrl;

  @override
  void initState() {
    super.initState();
    if (widget.block is PendingContentTextBlock) {
      _ctrl = TextEditingController(
        text: (widget.block as PendingContentTextBlock).body,
      );
    }
  }

  @override
  void didUpdateWidget(covariant ContentBlockTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Blocks are built without a Key in an index-based loop, so on
    // removal/reorder Flutter recycles this state slot for a different block —
    // carry the controller along.
    final wasText = oldWidget.block is PendingContentTextBlock;
    final isText = widget.block is PendingContentTextBlock;
    if (wasText != isText) {
      _ctrl?.dispose();
      _ctrl = isText
          ? TextEditingController(
              text: (widget.block as PendingContentTextBlock).body,
            )
          : null;
      return;
    }
    if (isText) {
      final newBody = (widget.block as PendingContentTextBlock).body;
      if (_ctrl != null && _ctrl!.text != newBody) {
        _ctrl!.text = newBody;
      }
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return switch (widget.block) {
      PendingContentTextBlock() => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              maxLines: 5,
              minLines: 2,
              decoration: InputDecoration(
                labelText: widget.textLabel,
                alignLabelWithHint: true,
              ),
              onChanged: widget.onChangedText,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Block entfernen',
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: widget.onRemove,
          ),
        ],
      ),
      PendingContentMediaBlock(file: final file, isVideo: final isVideo) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: isVideo
                  ? VideoThumbnail(file: file)
                  : Image.file(
                      file,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      semanticLabel: 'Bild-Vorschau',
                    ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Block entfernen',
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: widget.onRemove,
          ),
        ],
      ),
    };
  }
}
