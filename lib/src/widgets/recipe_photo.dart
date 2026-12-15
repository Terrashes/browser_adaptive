import 'package:flutter/material.dart';

/// Shows the dish or a small icon when the recipe has no photo.
class RecipePhoto extends StatelessWidget {
  const RecipePhoto({super.key, required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.restaurant_outlined)),
    );
    if (source.isEmpty) {
      return fallback;
    }
    final scheme = Uri.tryParse(source)?.scheme;

    final isNetworkImage = scheme == 'http' || scheme == 'https';
    final ImageProvider image = isNetworkImage
        ? NetworkImage(source)
        : AssetImage(source);

    return Image(
      image: image,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}
