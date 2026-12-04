import 'package:flutter/material.dart';

/// Shows an admin-provided network image, falling back to a bundled asset
/// while loading or when the URL fails.
class SmartImage extends StatelessWidget {
  const SmartImage({
    super.key,
    required this.asset,
    this.url,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  final String asset;
  final String? url;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final local = Image.asset(
      asset,
      fit: fit,
      alignment: alignment,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
    );
    if (url == null) return local;

    return Image.network(
      url!,
      fit: fit,
      alignment: alignment,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      loadingBuilder: (context, child, progress) => progress == null ? child : local,
      errorBuilder: (context, error, stack) => local,
    );
  }
}
