import 'package:material_ui/material_ui.dart';

/// A feed's icon, or the first letter of its title when it has none or it
/// fails to load (F2).
///
/// Images load as with D19's default, **Always**; the setting itself comes
/// with image loading in Phase 3.
class FeedIcon extends StatelessWidget {
  const FeedIcon({
    super.key,
    required this.title,
    this.iconUrl,
    this.size = 40,
  });

  final String title;
  final String? iconUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final letter = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: scheme.primaryContainer,
      child: Text(
        title.trim().isEmpty
            ? '?'
            : title.trim().characters.first.toUpperCase(),
        style: TextStyle(
          fontSize: size * 0.45,
          fontWeight: FontWeight.w600,
          color: scheme.onPrimaryContainer,
        ),
      ),
    );
    final url = iconUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.25),
      child: url == null || !url.startsWith('https://')
          ? letter
          : Image.network(
              url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => letter,
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : letter,
            ),
    );
  }
}
