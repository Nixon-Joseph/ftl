import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'image_store.dart';

/// An image loaded through FTL's [ImageStore], for [Image] widgets.
@immutable
class FtlImage extends ImageProvider<FtlImage> {
  const FtlImage(this.url, this.store);

  final Uri url;
  final ImageStore store;

  @override
  Future<FtlImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(FtlImage key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(
        codec: _codec(key, decode),
        scale: 1,
        debugLabel: '$url',
        informationCollector: () => [DiagnosticsProperty('URL', url)],
      );

  Future<ui.Codec> _codec(FtlImage key, ImageDecoderCallback decode) async {
    final bytes = await key.store.load(key.url);
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    return decode(buffer);
  }

  @override
  bool operator ==(Object other) =>
      other is FtlImage && other.url == url && identical(other.store, store);

  @override
  int get hashCode => Object.hash(url, store);

  @override
  String toString() => 'FtlImage($url)';
}
