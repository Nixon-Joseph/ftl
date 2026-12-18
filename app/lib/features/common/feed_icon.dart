import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/settings_store.dart';
import '../../images/ftl_image.dart';
import '../../providers.dart';
import '../../render/sanitizer.dart' show safeWebUri;

/// A feed's icon, or the first letter of its title when it has none or it
/// fails to load (F2).
///
/// The icon loads through FTL's image loader. With **Load images** set to
/// *Only when tapped*, the letter stays unless the icon is already on the
/// phone (D19).
class FeedIcon extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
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
    final url = safeWebUri(iconUrl);
    final mode = ref.watch(loadImagesProvider).value;
    final cached = url == null
        ? false
        : ref.watch(imageCachedProvider(url)).value;
    final load =
        url != null &&
        (mode == LoadImages.always ||
            (mode == LoadImages.whenTapped && cached == true));
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    // Decorative: the feed's title is always beside it (TalkBack, F2).
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.25),
        child: !load
            ? letter
            : Image(
                image: ResizeImage(
                  FtlImage(url, ref.watch(imageStoreProvider)),
                  width: pixels,
                  height: pixels,
                  policy: ResizeImagePolicy.fit,
                ),
                width: size,
                height: size,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => letter,
                frameBuilder: (_, child, frame, sync) =>
                    sync || frame != null ? child : letter,
              ),
      ),
    );
  }
}
