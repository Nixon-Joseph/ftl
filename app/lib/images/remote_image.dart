import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/settings_store.dart';
import '../providers.dart';
import 'ftl_image.dart';

/// A remote image that obeys **Load images** (D19): with *Only when tapped*
/// it's a placeholder showing the host until tapped, unless it's already on
/// the phone. Sized from [width] and [height] when the feed gives them.
class RemoteImage extends ConsumerStatefulWidget {
  const RemoteImage({
    super.key,
    required this.url,
    this.alt,
    this.width,
    this.height,
  });

  final Uri url;
  final String? alt;
  final int? width;
  final int? height;

  @override
  ConsumerState<RemoteImage> createState() => _RemoteImageState();
}

class _RemoteImageState extends ConsumerState<RemoteImage> {
  bool _tapped = false;

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(loadImagesProvider).value;
    final cached = ref.watch(imageCachedProvider(widget.url)).value;
    final store = ref.watch(imageStoreProvider);
    final description = widget.alt?.trim() ?? '';
    final label = description.isEmpty
        ? 'Image from ${widget.url.host}'
        : description;

    // Wait for the setting and the cache check, so nothing loads early.
    if (mode == null || cached == null) return _sized(const SizedBox());

    if (mode == LoadImages.whenTapped && !_tapped && !cached) {
      return _Placeholder(
        icon: Icons.image_outlined,
        title: description.isEmpty ? 'Image' : description,
        subtitle: '${widget.url.host} · tap to load',
        semanticsLabel: '$label. Tap to load',
        onTap: () => setState(() => _tapped = true),
      );
    }

    // The image says its description; a failed one says only that it
    // couldn't load (errorBuilder's widget replaces the image's semantics).
    return _sized(
      Image(
        image: FtlImage(widget.url, store),
        fit: BoxFit.contain,
        semanticLabel: label,
        frameBuilder: (_, child, frame, sync) => sync || frame != null
            ? child
            : Semantics(
                image: true,
                label: label,
                child: ColoredBox(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
              ),
        errorBuilder: (_, _, _) => _Placeholder(
          icon: Icons.broken_image_outlined,
          title: description.isEmpty ? 'Image' : description,
          subtitle: "${widget.url.host} · couldn't load",
          semanticsLabel: "$label. Couldn't load",
        ),
      ),
    );
  }

  /// Keeps the image's shape while it loads, never wider than given.
  Widget _sized(Widget child) {
    final w = widget.width, h = widget.height;
    if (w == null || h == null || w <= 0 || h <= 0) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: child,
      );
    }
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: w.toDouble()),
      child: AspectRatio(aspectRatio: w / h, child: child),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.semanticsLabel,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String semanticsLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: onTap != null,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Material(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(icon, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
