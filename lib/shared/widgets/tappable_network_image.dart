import 'package:flutter/material.dart';
import 'package:claep/shared/widgets/full_screen_image_viewer.dart';

/// Opens [FullScreenImageViewer] on tap with a shared [Hero]. The viewer
/// reloads the same [imageUrl] fresh (different cache size + BoxFit.contain).
class TappableNetworkImage extends StatelessWidget {
  final String imageUrl;
  final Object heroTag;
  final String semanticLabel;
  final Widget child;

  const TappableNetworkImage({
    super.key,
    required this.imageUrl,
    required this.heroTag,
    required this.semanticLabel,
    required this.child,
  });

  void _openViewer(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (_, _, _) => FullScreenImageViewer(
          imageUrl: imageUrl,
          heroTag: heroTag,
          semanticLabel: semanticLabel,
        ),
        // Fade the page only — the Hero handles the motion; a parallel modal
        // slide-up would look doubly animated.
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      hint: 'Doppeltippen, um in Vollbild zu öffnen',
      child: GestureDetector(
        onTap: () => _openViewer(context),
        child: Hero(tag: heroTag, child: child),
      ),
    );
  }
}
