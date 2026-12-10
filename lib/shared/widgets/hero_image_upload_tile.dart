import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:claep/shared/theme/extra_colors.dart';
import 'package:claep/shared/widgets/dashed_border.dart';
import 'package:claep/shared/widgets/text.dart';

/// Hero image upload tile: shows a 16:9 preview for a local [file] or network
/// [imageUrl] (tapping it calls [onPick] to swap), otherwise a dashed upload
/// area. Used in the create wizards and the group edit sheet.
class HeroImageUploadTile extends StatelessWidget {
  final File? file;
  final String? imageUrl;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final String uploadLabel;

  const HeroImageUploadTile({
    super.key,
    required this.file,
    this.imageUrl,
    required this.onPick,
    required this.onRemove,
    this.uploadLabel = 'Bild hochladen',
  });

  @override
  Widget build(BuildContext context) {
    final currentFile = file;
    if (currentFile != null) {
      return _HeroPreviewTile(
        imageProvider: FileImage(currentFile),
        onPick: onPick,
        onRemove: onRemove,
      );
    }
    final currentUrl = imageUrl;
    if (currentUrl != null && currentUrl.isNotEmpty) {
      return _HeroPreviewTile(
        imageProvider: CachedNetworkImageProvider(currentUrl),
        onPick: onPick,
        onRemove: onRemove,
      );
    }
    return _HeroUploadTile(onTap: onPick, label: uploadLabel);
  }
}

class _HeroUploadTile extends StatelessWidget {
  final VoidCallback onTap;
  final String label;
  const _HeroUploadTile({required this.onTap, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onSurfaceSecondary =
        theme.extension<ExtraColors>()!.onSurfaceSecondary;
    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Center(
            child: DashedBorder(
              color: scheme.outlineVariant,
              radius: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.upload_file_outlined,
                      size: 24,
                      color: onSurfaceSecondary,
                    ),
                    TextButton.icon(
                      onPressed: onTap,
                      icon: Icon(Icons.add, color: scheme.primary),
                      label: LabelLarge(text: label, color: scheme.primary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroPreviewTile extends StatelessWidget {
  final ImageProvider imageProvider;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  const _HeroPreviewTile({
    required this.imageProvider,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          label: 'Titelbild-Vorschau',
          hint: 'Doppeltippen, um ein anderes Bild zu wählen',
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPick,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image(
                  image: imageProvider,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
        TextButton.icon(
          onPressed: onRemove,
          icon: const Icon(Icons.delete_outline),
          label: const Text('Bild entfernen'),
        ),
      ],
    );
  }
}
